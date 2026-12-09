# Godot AI Bridge

An experimental Godot Editor-to-MCP bridge for connecting an MCP-capable AI client to a running Godot editor.

**Status: 0.2.0-dev — experimental source release.** The Godot addon and Android companion source are provided for testing. This is not a production-ready remote-control service; no prebuilt APK is supplied.

## Current implemented features

The addon starts a loopback HTTP endpoint on 127.0.0.1:39050 with a random session-protected MCP path. It currently exposes 9 tools: project status, project file listing/reading/writing, edited scene tree inspection, editor selection inspection, node creation, and scene saving.

See docs/TOOLS.md, docs/SECURITY.md, and docs/ROADMAP.md.

## Install the Godot addon

1. Download the Godot-AI-Bridge-Godot-Addon archive from GitHub Releases.
2. Extract it.
3. Copy addons/godot_ai_bridge into your Godot project's addons/ folder.
4. In Godot, open Project → Project Settings → Plugins and enable Godot AI Bridge.
5. Open the Godot AI Bridge dock to view the local endpoint.

## Android companion

AndroidCompanion contains a Gradle project skeleton. It still requires an Android-compatible cloudflared ARM64 executable at app/src/main/assets/arm64-v8a/cloudflared. That binary is not bundled, so the companion cannot establish a public tunnel yet. Never substitute a Linux desktop binary.

## Validation and limitations

The Python validator checks source structure, tool dispatch names, Android manifest XML, and required build files. It does not compile GDScript or Kotlin, run Godot, verify full MCP Streamable HTTP compliance, or test on a phone. Keep the local endpoint private.

## License

No license has been assigned. All rights reserved by the repository owner unless a license file is added.
