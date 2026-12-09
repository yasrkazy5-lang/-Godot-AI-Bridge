@tool
extends EditorPlugin

const SERVER_SCRIPT = preload("res://addons/godot_ai_bridge/scripts/mcp_server.gd")
var server
var dock: VBoxContainer
var status_label: Label
var url_label: Label

func _enter_tree() -> void:
	server = SERVER_SCRIPT.new()
	server.editor_interface = get_editor_interface()
	server.undo_redo = get_undo_redo()
	server.project_root = ProjectSettings.globalize_path("res://")
	add_child(server)
	_build_dock()
	add_control_to_dock(DOCK_SLOT_RIGHT_UL, dock)
	server.started.connect(_on_started)
	server.stopped.connect(_on_stopped)
	server.start_server()

func _exit_tree() -> void:
	if is_instance_valid(server):
		server.stop_server()
	if is_instance_valid(dock):
		remove_control_from_docks(dock)
		dock.queue_free()

func _build_dock() -> void:
	dock = VBoxContainer.new()
	dock.name = "Godot AI Bridge"
	var title := Label.new()
	title.text = "Godot AI Bridge 0.2"
	title.add_theme_font_size_override("font_size", 18)
	dock.add_child(title)
	status_label = Label.new()
	status_label.text = "Starting local MCP server…"
	dock.add_child(status_label)
	var endpoint_title := Label.new()
	endpoint_title.text = "Session-protected MCP endpoint"
	dock.add_child(endpoint_title)
	url_label = Label.new()
	url_label.text = "http://127.0.0.1:39050" + str(server.get("_mcp_path"))
	url_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dock.add_child(url_label)
	var copy_btn := Button.new()
	copy_btn.text = "Copy local MCP URL"
	copy_btn.pressed.connect(_copy_local_url)
	dock.add_child(copy_btn)
	var actions := HBoxContainer.new()
	var stop_btn := Button.new()
	stop_btn.text = "Stop"
	stop_btn.pressed.connect(server.stop_server)
	actions.add_child(stop_btn)
	var start_btn := Button.new()
	start_btn.text = "Start"
	start_btn.pressed.connect(server.start_server)
	actions.add_child(start_btn)
	dock.add_child(actions)
	var refresh_btn := Button.new()
	refresh_btn.text = "Generate new session link"
	refresh_btn.pressed.connect(_new_session)
	dock.add_child(refresh_btn)
	var note := Label.new()
	note.text = "Cloudflare URL is not available until the Android companion is integrated and running. Keep this local endpoint private."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dock.add_child(note)

func _copy_local_url() -> void:
	DisplayServer.clipboard_set("http://127.0.0.1:39050" + str(server.get("_mcp_path")))

func _new_session() -> void:
	server.set("_session_id", str(Crypto.new().generate_random_bytes(16).hex_encode()))
	server.set("_mcp_path", "/mcp/" + str(server.get("_session_id")))
	url_label.text = "http://127.0.0.1:39050" + str(server.get("_mcp_path"))

func _on_started() -> void:
	status_label.text = "Local MCP server: RUNNING"

func _on_stopped() -> void:
	status_label.text = "Local MCP server: STOPPED"
