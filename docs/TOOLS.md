# MCP tool catalog — 0.2.0-dev

The current source implements 9 tools. Earlier planning notes mentioned a larger target list; those tools are not implemented in this snapshot.

| Tool | Purpose |
|---|---|
| godot_ping | Check bridge status |
| project_info | Get project/editor metadata |
| list_files | List project-relative files |
| read_file | Read a UTF-8 project file |
| write_file | Write a UTF-8 project file |
| get_scene_tree | Inspect the edited scene tree |
| get_editor_selection | Inspect selected nodes |
| create_node | Add a node to the edited scene |
| save_scene | Save the edited scene |

File operations are restricted to the project root and capped at 2 MiB. Scene inspection is depth-limited. This experimental HTTP JSON-RPC implementation has not been verified for full MCP Streamable HTTP compatibility.
