# Godot AI Bridge 0.2.0-dev

Android-first Godot Editor MCP bridge prototype.

## Features in this development snapshot

- Godot EditorPlugin dock with local server lifecycle controls.
- Session-protected local MCP endpoint design.
- Planned tool surface for project files, scenes, nodes, scripts, animations, shaders, materials, textures and meshes.
- Android companion source scaffold for starting a user-controlled Cloudflare Quick Tunnel.
- Documentation covering security, tool scope and roadmap.

## Important limitations

This is a development source snapshot, not a ready-to-install release.

- The complete MCP server source must be present and validated before packaging.
- No Android ARM64 cloudflared executable is bundled.
- No companion APK has been built or device-tested.
- The MCP HTTP transport is not yet verified against the full Streamable HTTP specification.
- Godot 4.7 Android Editor compatibility has not yet been confirmed on a physical device.

Do not use this build to expose a production project or sensitive files.
