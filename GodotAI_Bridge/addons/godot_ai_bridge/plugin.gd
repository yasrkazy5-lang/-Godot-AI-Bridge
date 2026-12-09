@tool
extends EditorPlugin

const SERVER_SCRIPT = preload("res://addons/godot_ai_bridge/scripts/mcp_server.gd")

var server
var main_panel: VBoxContainer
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
	main_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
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
	var theme := get_editor_interface().get_editor_theme()
	if theme and theme.has_icon("Network", "EditorIcons"):
		return theme.get_icon("Network", "EditorIcons")
	return null


func _make_visible(visible: bool) -> void:
	if is_instance_valid(main_panel):
		main_panel.visible = visible
		if visible:
			main_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			main_panel.queue_sort()


func _build_main_screen() -> void:
	# Use a Container as the root so the editor calculates the panel layout.
	# A plain Control root can receive a zero-sized rect in some mobile editor layouts.
	main_panel = VBoxContainer.new()
	main_panel.name = "GodotAI_Bridge_MainScreen"
	main_panel.custom_minimum_size = Vector2(0, 420)
	main_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_panel.add_theme_constant_override("separation", 10)

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
	main_panel.add_child(margin)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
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
	description.text = "MCP connection controls"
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
	endpoint_title.text = "MCP ADDRESS"
	content.add_child(endpoint_title)

	url_label = Label.new()
	url_label.text = _get_local_url()
	url_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	url_label.selectable = true
	content.add_child(url_label)

	_add_action_button(content, "COPY MCP ADDRESS", _copy_local_url)
	_add_action_button(content, "START SERVER", _start_server)
	_add_action_button(content, "STOP SERVER", _stop_server)
	_add_action_button(content, "NEW SESSION", _new_session)

	var note := Label.new()
	note.text = "Address is local to this device: 127.0.0.1:39050. Remote access is not configured."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(note)


func _add_action_button(parent: VBoxContainer, button_text: String, action: Callable) -> void:
	var button := Button.new()
	button.text = button_text
	button.custom_minimum_size = Vector2(0, 56)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.focus_mode = Control.FOCUS_ALL
	button.pressed.connect(action)
	parent.add_child(button)


func _get_local_url() -> String:
	if not is_instance_valid(server):
		return "Server is not initialized"
	return "http://127.0.0.1:39050" + str(server.get("_mcp_path"))


func _copy_local_url() -> void:
	DisplayServer.clipboard_set(_get_local_url())
	status_label.text = "MCP address copied."


func _new_session() -> void:
	server.call("_new_session")
	url_label.text = _get_local_url()
	status_label.text = "New session generated."


func _start_server() -> void:
	server.start_server()
	if not server.started.is_connected(_on_started):
		status_label.text = "Could not confirm server status. Check the Output panel."


func _stop_server() -> void:
	server.stop_server()


func _on_started() -> void:
	if is_instance_valid(status_label):
		status_label.text = "RUNNING - MCP server is listening."


func _on_stopped() -> void:
	if is_instance_valid(status_label):
		status_label.text = "STOPPED - MCP server is not listening."
