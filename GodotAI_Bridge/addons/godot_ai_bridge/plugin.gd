@tool
extends EditorPlugin

const SERVER_SCRIPT = preload("res://addons/godot_ai_bridge/scripts/mcp_server.gd")

var server: Node
var main_panel: Control
var status_label: Label
var url_label: Label


func _enter_tree() -> void:
	server = SERVER_SCRIPT.new()
	server.editor_interface = get_editor_interface()
	server.undo_redo = get_undo_redo()
	server.project_root = ProjectSettings.globalize_path("res://")
	add_child(server)

	_build_main_screen()
	get_editor_interface().get_editor_main_screen().add_child(main_panel)

	server.started.connect(_on_started)
	server.stopped.connect(_on_stopped)
	server.start_server()


func _exit_tree() -> void:
	if is_instance_valid(server):
		server.stop_server()
	if is_instance_valid(main_panel):
		main_panel.get_parent().remove_child(main_panel)
		main_panel.queue_free()


# Display this plugin as a main-screen tab beside 2D, 3D, Script and AssetLib.
func _has_main_screen() -> bool:
	return true


func _get_plugin_name() -> String:
	return "AI Bridge"


func _make_visible(visible: bool) -> void:
	if is_instance_valid(main_panel):
		main_panel.visible = visible


func _build_main_screen() -> void:
	main_panel = PanelContainer.new()
	main_panel.name = "GodotAI_Bridge_MainScreen"
	main_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	main_panel.visible = false

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_panel.add_child(scroll)

	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 12)
	scroll.add_child(content)

	var title := Label.new()
	title.text = "Godot AI Bridge"
	title.add_theme_font_size_override("font_size", 24)
	content.add_child(title)

	var description := Label.new()
	description.text = "Connect an MCP client to control this Godot project."
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(description)

	var status_title := Label.new()
	status_title.text = "Server status"
	content.add_child(status_title)

	status_label = Label.new()
	status_label.text = "Starting local MCP server..."
	content.add_child(status_label)

	var endpoint_title := Label.new()
	endpoint_title.text = "Local MCP endpoint"
	content.add_child(endpoint_title)

	url_label = Label.new()
	url_label.text = _get_local_url()
	url_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	url_label.selectable = true
	content.add_child(url_label)

	var copy_button := Button.new()
	copy_button.text = "Copy MCP URL"
	copy_button.custom_minimum_size.y = 44
	copy_button.pressed.connect(_copy_local_url)
	content.add_child(copy_button)

	var actions := HBoxContainer.new()
	content.add_child(actions)

	var start_button := Button.new()
	start_button.text = "Start server"
	start_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start_button.custom_minimum_size.y = 44
	start_button.pressed.connect(_start_server)
	actions.add_child(start_button)

	var stop_button := Button.new()
	stop_button.text = "Stop server"
	stop_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stop_button.custom_minimum_size.y = 44
	stop_button.pressed.connect(_stop_server)
	actions.add_child(stop_button)

	var new_session_button := Button.new()
	new_session_button.text = "Generate new session link"
	new_session_button.custom_minimum_size.y = 44
	new_session_button.pressed.connect(_new_session)
	content.add_child(new_session_button)

	var note := Label.new()
	note.text = "This is a local-only address (127.0.0.1). A public Cloudflare URL is not available yet; the Android companion tunnel still needs to be integrated."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(note)


func _get_local_url() -> String:
	return "http://127.0.0.1:39050" + str(server.get("_mcp_path"))


func _copy_local_url() -> void:
	DisplayServer.clipboard_set(_get_local_url())
	status_label.text = "MCP URL copied to clipboard."


func _new_session() -> void:
	server.call("_new_session")
	url_label.text = _get_local_url()
	status_label.text = "A new session link was generated."


func _start_server() -> void:
	server.start_server()
	if not server.started.is_connected(_on_started):
		status_label.text = "Could not confirm server status. Check the Output panel."


func _stop_server() -> void:
	server.stop_server()


func _on_started() -> void:
	status_label.text = "RUNNING - local MCP server is listening."


func _on_stopped() -> void:
	status_label.text = "STOPPED - local MCP server is not listening."
