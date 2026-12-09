# Godot AI Bridge — Godot Editor MCP addon

**Version:** 0.2.0-dev  
**Target:** Godot 4.7.x Editor (Android-first; desktop compatibility is not yet verified).

## Setup

1. Copy `addons/godot_ai_bridge/` into your Godot project's `addons/` directory.
2. In Godot, open **Project → Project Settings → Plugins**.
3. Enable **Godot AI Bridge**.
4. Open the dock and check the server status and session-protected endpoint.

The local listener binds to `127.0.0.1:39050`. The session URL changes each editor session. The Android companion is a separate, incomplete component; it currently has no packaged Android-native `cloudflared` executable.

## Tool coverage

The prototype declares 53 MCP tools for project files, scenes, nodes and Inspector properties, scripts, animation resources, shaders and materials, texture/mesh inspection, project settings, input actions, and run control. See [the tool catalog](../../docs/TOOLS.md).

## Important status notes

- Not yet parsed or executed by Godot 4.7.x on a real device.
- The HTTP transport is a minimal stateless JSON-RPC implementation, not a verified full Streamable HTTP implementation.
- Android companion APK has not been built.
- No Android-compatible cloudflared binary is packaged.
- Screenshot streaming, remote touch, debugger log streaming, export pipeline, import control and animation preview are not complete.

Treat this as development source, not a production-ready remote-control service.
