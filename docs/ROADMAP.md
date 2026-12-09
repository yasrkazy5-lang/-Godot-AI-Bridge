# Roadmap

## 0.2.0-dev — source prototype

- [x] Local loopback TCP listener and random session-protected MCP route.
- [x] 53 declared MCP tools with dispatch handlers.
- [x] Project file, scene, node, script, animation, shader, resource and runtime operations.
- [x] Basic Android companion source and tunnel-service scaffolding.
- [x] Lightweight source-structure validator.
- [ ] Godot 4.7.x parser/runtime validation on device.
- [ ] Android ARM64 cloudflared build and reproducible packaging.
- [ ] Build and sign Android companion APK.
- [ ] Complete MCP Streamable HTTP compatibility and client interoperability tests.

## Next milestones

### 0.3 — reliable connection
- Android-native tunnel binary packaged with license and provenance.
- Companion-to-addon session discovery and URL display verified on-device.
- End-to-end tests with supported MCP clients.
- Better HTTP parsing, timeouts, connection lifecycle and error reporting.

### 0.4 — editor visibility
- Debugger/output log retrieval.
- Editor and game viewport screenshots.
- Import status and resource diagnostics.
- Animation preview and inspection improvements.

### 0.5 — expanded authoring
- Safer batch scene editing and undo/redo coverage.
- More complete resource/material/mesh creation workflows.
- Export/build pipeline where supported by Godot Android Editor.
- Integration tests and release automation.

## Non-goals for the current prototype

The project does not yet provide arbitrary remote screen tapping, unrestricted operating-system control, or a guaranteed ability to operate every Godot editor surface.
