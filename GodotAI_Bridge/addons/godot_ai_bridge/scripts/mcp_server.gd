@tool
extends Node

signal started
signal stopped

const PORT := 39050
const MAX_BYTES := 2097152
const PROTOCOL_VERSION := "2024-11-05"

var editor_interface: EditorInterface
var undo_redo: EditorUndoRedoManager
var project_root := ""
var _tcp := TCPServer.new()
var _peers: Array[StreamPeerTCP] = []
var _buffers: Dictionary = {}
var _session_id := ""
var _mcp_path := ""

func _ready() -> void:
	_new_session()

func _process(_delta: float) -> void:
	if not _tcp.is_listening():
		return
	if _tcp.is_connection_available():
		var peer := _tcp.take_connection()
		if peer:
			_peers.append(peer)
			_buffers[peer.get_instance_id()] = ""
	for peer in _peers.duplicate():
		peer.poll()
		if peer.get_status() == StreamPeerTCP.STATUS_NONE or peer.get_status() == StreamPeerTCP.STATUS_ERROR:
			_drop_peer(peer)
			continue
		var count: int = peer.get_available_bytes()
		if count <= 0:
			continue
		var packet: Array = peer.get_data(count)
		if packet[0] != OK:
			_drop_peer(peer)
			continue
		var key: int = peer.get_instance_id()
		var received_bytes: PackedByteArray = packet[1]
		var raw: String = str(_buffers.get(key, "")) + received_bytes.get_string_from_utf8()
		_buffers[key] = raw
		_handle_if_complete(peer, raw)

func start_server() -> void:
	if _tcp.is_listening():
		return
	var err := _tcp.listen(PORT, "127.0.0.1")
	if err != OK:
		push_error("Godot AI Bridge listen failed: %s" % err)
		return
	started.emit()

func stop_server() -> void:
	if _tcp.is_listening():
		_tcp.stop()
	for peer in _peers.duplicate():
		_drop_peer(peer)
	stopped.emit()

func _exit_tree() -> void:
	stop_server()

func _new_session() -> void:
	_session_id = Crypto.new().generate_random_bytes(16).hex_encode()
	_mcp_path = "/mcp/" + _session_id

func _drop_peer(peer: StreamPeerTCP) -> void:
	_buffers.erase(peer.get_instance_id())
	_peers.erase(peer)
	peer.disconnect_from_host()

func _handle_if_complete(peer: StreamPeerTCP, raw: String) -> void:
	var split_at := raw.find("\r\n\r\n")
	if split_at < 0:
		return
	var lines := raw.substr(0, split_at).split("\r\n")
	var first := lines[0].split(" ")
	if first.size() < 2:
		_send(peer, 400, {"error":"Bad request"})
		return
	var method: String = first[0]
	var path: String = first[1]
	var length := 0
	for line in lines:
		if line.to_lower().begins_with("content-length:"):
			length = int(line.get_slice(":", 1).strip_edges())
	if length > MAX_BYTES:
		_send(peer, 413, {"error":"Request too large"})
		return
	var body := raw.substr(split_at + 4)
	if method == "GET" and path == "/health":
		_send(peer, 200, {"ok":true,"session":_session_id,"mcp_path":_mcp_path})
		return
	if method != "POST" or path != _mcp_path:
		_send(peer, 404, {"error":"Not found"})
		return
	if body.to_utf8_buffer().size() < length:
		return
	var request = JSON.parse_string(body)
	if typeof(request) != TYPE_DICTIONARY:
		_send(peer, 400, {"error":"Invalid JSON"})
		return
	var response := _rpc(request)
	if response.is_empty():
		_send(peer, 202, {})
	else:
		_send(peer, 200, response)

func _send(peer: StreamPeerTCP, status: int, payload: Dictionary) -> void:
	var body := JSON.stringify(payload)
	var reason := "OK" if status == 200 else ("Accepted" if status == 202 else "Error")
	var response := "HTTP/1.1 %d %s\r\nContent-Type: application/json\r\nContent-Length: %d\r\nConnection: close\r\nAccess-Control-Allow-Origin: *\r\n\r\n%s" % [status, reason, body.to_utf8_buffer().size(), body]
	peer.put_data(response.to_utf8_buffer())
	_drop_peer(peer)

func _rpc(request: Dictionary) -> Dictionary:
	var method := str(request.get("method", ""))
	var request_id = request.get("id", null)
	var params: Dictionary = request.get("params", {})
	if method.begins_with("notifications/"):
		return {}
	if method == "initialize":
		return _result(request_id, {"protocolVersion":PROTOCOL_VERSION,"capabilities":{"tools":{}},"serverInfo":{"name":"godot-ai-bridge","version":"0.2.0-dev"}})
	if method == "ping":
		return _result(request_id, {})
	if method == "tools/list":
		return _result(request_id, {"tools":_tools()})
	if method == "tools/call":
		var output := _call_tool(str(params.get("name","")), params.get("arguments",{}))
		return _result(request_id, {"content":[{"type":"text","text":JSON.stringify(output)}],"isError":bool(output.get("isError",false))})
	return {"jsonrpc":"2.0","id":request_id,"error":{"code":-32601,"message":"Method not found"}}

func _result(request_id, value: Dictionary) -> Dictionary:
	return {"jsonrpc":"2.0","id":request_id,"result":value}

func _tools() -> Array:
	return [
		{"name":"godot_ping","description":"Check bridge status.","inputSchema":{"type":"object","properties":{}}},
		{"name":"project_info","description":"Get Godot project information.","inputSchema":{"type":"object","properties":{}}},
		{"name":"list_files","description":"List project-relative files.","inputSchema":{"type":"object","properties":{"path":{"type":"string"}}}},
		{"name":"read_file","description":"Read a UTF-8 project file.","inputSchema":{"type":"object","properties":{"path":{"type":"string"}},"required":["path"]}},
		{"name":"write_file","description":"Write a UTF-8 project file.","inputSchema":{"type":"object","properties":{"path":{"type":"string"},"content":{"type":"string"}},"required":["path","content"]}},
		{"name":"get_scene_tree","description":"Inspect the edited scene tree.","inputSchema":{"type":"object","properties":{}}},
		{"name":"get_editor_selection","description":"Inspect selected scene nodes.","inputSchema":{"type":"object","properties":{}}},
		{"name":"create_node","description":"Create a node in the edited scene.","inputSchema":{"type":"object","properties":{"class_name":{"type":"string"},"name":{"type":"string"},"parent_path":{"type":"string"}},"required":["class_name","name"]}},
		{"name":"save_scene","description":"Save the edited scene.","inputSchema":{"type":"object","properties":{}}}
	]

func _call_tool(name: String, args: Dictionary) -> Dictionary:
	match name:
		"godot_ping":
			return {"ok":true,"session":_session_id}
		"project_info":
			return {"name":ProjectSettings.get_setting("application/config/name","Godot Project"),"root":project_root,"version":Engine.get_version_info(),"scene":_scene_path()}
		"list_files":
			return {"entries":_list_files(str(args.get("path","")))}
		"read_file":
			return _read_file(str(args.get("path","")))
		"write_file":
			return _write_file(str(args.get("path","")),str(args.get("content","")))
		"get_scene_tree":
			var root := _scene_root()
			return {"tree":_node_data(root)} if root else {"error":"No edited scene"}
		"get_editor_selection":
			var nodes: Array = []
			if editor_interface:
				for node in editor_interface.get_selection().get_selected_nodes():
					nodes.append({"name":str(node.name),"path":str(node.get_path()),"type":node.get_class()})
			return {"nodes":nodes}
		"create_node":
			return _create_node(args)
		"save_scene":
			if not editor_interface or not _scene_root():
				return {"error":"No edited scene"}
			var err := editor_interface.save_scene()
			return {"ok":err == OK,"error_code":err}
		_:
			return {"isError":true,"error":"Unknown tool: "+name}

func _safe_path(relative: String) -> String:
	if relative.is_empty() or relative.begins_with("/") or relative.contains(":"):
		return ""
	var full := project_root.path_join(relative).simplify_path()
	if full != project_root and not full.begins_with(project_root.trim_suffix("/") + "/"):
		return ""
	return full

func _list_files(relative: String) -> Array:
	var folder := project_root if relative.is_empty() else _safe_path(relative)
	if folder.is_empty():
		return []
	var dir := DirAccess.open(folder)
	if not dir:
		return []
	var items: Array = []
	dir.list_dir_begin()
	var entry := dir.get_next()
	while not entry.is_empty():
		if entry != "." and entry != ".." and entry != ".godot":
			items.append({"name":entry,"is_dir":dir.current_is_dir()})
		entry = dir.get_next()
	dir.list_dir_end()
	return items

func _read_file(relative: String) -> Dictionary:
	var full := _safe_path(relative)
	if full.is_empty() or not FileAccess.file_exists(full):
		return {"error":"File not found or path rejected"}
	var file := FileAccess.open(full,FileAccess.READ)
	if not file:
		return {"error":"Open failed","code":FileAccess.get_open_error()}
	if file.get_length() > MAX_BYTES:
		return {"error":"File exceeds 2 MiB limit"}
	return {"path":relative,"content":file.get_as_text()}

func _write_file(relative: String, content: String) -> Dictionary:
	var full := _safe_path(relative)
	if full.is_empty():
		return {"error":"Path rejected"}
	if content.to_utf8_buffer().size() > MAX_BYTES:
		return {"error":"Content exceeds 2 MiB limit"}
	var err := DirAccess.make_dir_recursive_absolute(full.get_base_dir())
	if err != OK:
		return {"error":"Could not create parent directory","code":err}
	var file := FileAccess.open(full,FileAccess.WRITE)
	if not file:
		return {"error":"Write failed","code":FileAccess.get_open_error()}
	file.store_string(content)
	return {"ok":true,"path":relative,"bytes":content.to_utf8_buffer().size()}

func _scene_root() -> Node:
	return editor_interface.get_edited_scene_root() if editor_interface else null

func _scene_path() -> String:
	var root := _scene_root()
	return root.scene_file_path if root else ""

func _node_data(node: Node, depth: int = 0) -> Dictionary:
	var value := {"name":str(node.name),"type":node.get_class(),"path":str(node.get_path()),"children":[]}
	if depth >= 12:
		value["truncated"] = true
		return value
	for child in node.get_children():
		value["children"].append(_node_data(child,depth+1))
	return value

func _create_node(args: Dictionary) -> Dictionary:
	var root := _scene_root()
	if not root:
		return {"error":"No edited scene"}
	var node_class := str(args.get("class_name",""))
	if not ClassDB.can_instantiate(node_class):
		return {"error":"Unknown Godot class"}
	var node := ClassDB.instantiate(node_class) as Node
	if not node:
		return {"error":"Class is not a Node"}
	var parent_path := str(args.get("parent_path","."))
	var parent: Node = root if parent_path == "." or parent_path.is_empty() else root.get_node_or_null(parent_path)
	if not parent:
		node.free()
		return {"error":"Parent node not found"}
	node.name = str(args.get("name",node_class))
	parent.add_child(node)
	node.owner = root
	return {"ok":true,"name":str(node.name),"path":str(node.get_path()),"type":node_class}
