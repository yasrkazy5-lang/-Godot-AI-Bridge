# Godot AI Bridge

Android-first MCP bridge for controlling the **Godot 4.7 editor** from an MCP-capable AI client.

> **Status: 0.2.0-dev source prototype.** The repository contains source code and packaging workflows. It is not yet a tested Android APK or a production-ready remote MCP server.

## Components

- `GodotAI_Bridge/` — Godot EditorPlugin and local MCP server.
- `AndroidCompanion/` — Android companion app source intended to run Cloudflare Quick Tunnel.
- `docs/` — tool catalog, security notes and roadmap.
- `tools/validate_source.py` — lightweight source-structure validation.

## Current capabilities

The addon declares 53 MCP tools covering project files, scene tree and nodes, Inspector properties, scripts, animation resources, shaders/materials/textures/meshes, project settings, input map, and editor run control.

See [the tool catalog](docs/TOOLS.md) for names and arguments.

## Installation (addon source)

1. Copy `GodotAI_Bridge/addons/godot_ai_bridge` into your Godot project's `addons/` directory.
2. Open **Project → Project Settings → Plugins**.
3. Enable **Godot AI Bridge**.
4. Open the dock and confirm that the local server starts.

The server listens on `127.0.0.1:39050` and exposes a random session-protected MCP path. The companion app is not yet ready to create a working public tunnel because its Android-native `cloudflared` executable is not included.

## Validation status

The included validator checks tool/handler consistency and Android manifest XML structure. It does **not** compile GDScript/Kotlin, run Godot, verify MCP Streamable HTTP compliance, or test on a physical Android device.

Before using this with a real project, review [Security](docs/SECURITY.md) and [Roadmap](docs/ROADMAP.md).

## Release artifacts

A tagged GitHub Release is intended to contain:
- A Godot addon ZIP for manual installation.
- A full source ZIP including the Android companion.

The Android APK will only be published after a reproducible Android build and device testing. Do not treat the current development source as a ready-to-install app.

## License

No license has been assigned yet. All rights reserved by the repository owner unless a license file is added.
