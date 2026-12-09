@tool
extends EditorPlugin

const SERVER_SCRIPT = preload("res://addons/godot_ai_bridge/scripts/mcp_server.gd")

# Keep this untyped: the preloaded script exposes custom signals and properties.
var server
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
	var editor_screen := get_editor_interface().get_editor_main_screen()
	editor_screen.add_child(main_panel)
	# The editor main screen is a VBoxContainer. Its children must request
	# vertical expansion or a zero-height Control can produce a blank tab.
	main_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_panel.visible = false

	server.started.connect(_on_started)
	server.stopped.connect(_on_stopped)
	server.start_server()


func _exit_tree() -> void:
	if is_instance_valid(server):
		server.stop_server()
	if is_instance_valid(main_panel):
		if main_panel.get_parent():
			main_panel.get_parent().remove_child(main_panel)
		main_panel.queue_free()


func _has_main_screen() -> bool:
	return true


func _get_plugin_name() -> String:
	return "AI Bridge"


func _get_plugin_icon() -> Texture2D:
	return get_editor_interface().get_editor_theme().get_icon("Network", "EditorIcons")


func _make_visible(visible: bool) -> void:
	if is_instance_valid(main_panel):
		main_panel.visible = visible


func _build_main_screen() -> void:
	main_panel = Control.new()
	main_panel.name = "GodotAI_Bridge_MainScreen"
	main_panel.custom_minimum_size = Vector2(0, 420)
	main_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
	main_panel.add_child(margin)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_child(scroll)

	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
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
	status_title.text = "SERVER STATUS"
	content.add_child(status_title)

	status_label = Label.new()
	status_label.text = "Starting local MCP server..."
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(status_label)

	var endpoint_title := Label.new()
	endpoint_title.text = "LOCAL MCP ENDPOINT"
	content.add_child(endpoint_title)

	url_label = Label.new()
	url_label.text = _get_local_url()
	url_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	url_label.selectable = true
	content.add_child(url_label)

	var copy_button := Button.new()
	copy_button.text = "COPY MCP URL"
	copy_button.custom_minimum_size = Vector2(0, 52)
	copy_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copy_button.pressed.connect(_copy_local_url)
	content.add_child(copy_button)

	var start_button := Button.new()
	start_button.text = "START SERVER"
	start_button.custom_minimum_size = Vector2(0, 52)
	start_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start_button.pressed.connect(_start_server)
	content.add_child(start_button)

	var stop_button := Button.new()
	stop_button.text = "STOP SERVER"
	stop_button.custom_minimum_size = Vector2(0, 52)
	stop_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stop_button.pressed.connect(_stop_server)
	content.add_child(stop_button)

	var new_session_button := Button.new()
	new_session_button.text = "GENERATE NEW SESSION"
	new_session_button.custom_minimum_size = Vector2(0, 52)
	new_session_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	new_session_button.pressed.connect(_new_session)
	content.add_child(new_session_button)

	var note := Label.new()
	note.text = "Local endpoint only: 127.0.0.1. Public Cloudflare access is not configured yet."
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
