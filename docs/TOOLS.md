# MCP tool catalog

The addon declares **53 tools**. This catalog describes the current development-prototype surface; all tools require on-device validation.

| Tool | Purpose |
|---|---|
| `godot_ping` | Check bridge, Godot version and session. |
| `project_info` | Read project metadata and root settings. |
| `list_files` | List project files recursively. |
| `search_files` | Search text in project files. |
| `read_file` / `write_file` | Read or write UTF-8 project files. |
| `delete_file` | Delete a project file; requires confirmation. |
| `get_scene_tree` | Inspect the edited scene tree. |
| `get_editor_selection` | Read current editor selection. |
| `get_node_properties` | Inspect node properties. |
| `set_node_property` | Change an existing node property. |
| `create_node` / `delete_node` | Add or remove scene nodes. |
| `rename_node` / `reparent_node` | Rename or move scene nodes. |
| `save_scene` / `open_scene` / `create_scene` | Save, open or create scenes. |
| `validate_scene` | Check whether the edited scene can be packed. |
| `create_script` / `attach_script` | Create and attach GDScript files. |
| `set_script_source` | Replace a script's source. |
| `get_script_errors` | Inspect script load/parse errors where available. |
| `open_script_in_editor` | Open a script in the editor. |
| `select_file_in_filesystem` | Select a file in the FileSystem dock. |
| `run_project` / `run_current_scene` / `run_custom_scene` | Start project or scene execution. |
| `stop_running` / `get_runtime_status` | Stop and inspect runtime state. |
| `get_editor_settings` | Read selected editor settings. |
| `set_project_setting` / `get_project_setting` | Read or change project settings. |
| `create_animation` | Create an Animation resource. |
| `add_animation_track` | Add a value track and key. |
| `add_method_track_key` | Add a method-call animation key. |
| `inspect_animation` | Inspect AnimationPlayer animations and tracks. |
| `create_resource` / `inspect_resource` | Create or inspect built-in resources. |
| `create_shader` / `validate_shader` | Create and validate shader resources. |
| `create_shader_material` | Create a ShaderMaterial from a shader. |
| `set_shader_parameter` | Set a ShaderMaterial uniform. |
| `create_standard_material` | Create a StandardMaterial3D. |
| `inspect_texture` | Inspect texture dimensions and format. |
| `inspect_mesh` | Inspect mesh surfaces and bounds. |
| `create_mesh_preview` | Render a mesh preview PNG. |
| `assign_resource_to_node` | Assign a loaded resource to a node property. |
| `inspect_node_connections` | Inspect node signal connections. |
| `import_status` | Report project import scan status. |
| `get_input_map` / `set_input_action` | Inspect input actions or set their deadzone. |
| `get_capabilities` | List supported feature groups and known limitations. |

**Important:** the current HTTP implementation is minimal and stateless. Tool declaration does not imply that every editor operation has been verified on Godot 4.7 Android.
