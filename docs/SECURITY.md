# Security notes

Godot AI Bridge exposes editor actions and project file operations through a local listener.

## Current protections

- TCP listener binds to loopback only: `127.0.0.1:39050`.
- MCP endpoint uses a random 128-bit session path generated when the addon starts.
- HTTP request and project-file sizes are capped.
- Project file paths are checked to prevent escaping the project root.
- Destructive file and scene-node operations require explicit `confirm=true`.
- Selected editor mutations use Godot's undo/redo manager where available.

## Operational risks

The session URL is a bearer secret. Anyone who obtains the full URL may be able to invoke exposed tools through the tunnel. Never post it in public issues, screenshots, or chat rooms. Stop the tunnel when it is not needed and rotate the session path after suspected exposure.

The current transport and tool set have not undergone a security audit. Do not expose a production project or valuable credentials to an untrusted MCP client. Keep backups and use version control.

## Before production

- Implement and test MCP Streamable HTTP, including session lifecycle and protocol negotiation.
- Add authentication beyond an unguessable URL.
- Add per-tool authorization and safer default scopes.
- Add audit logs and rate limiting.
- Test path handling, symlinks, large payloads and malformed requests on Android.
- Review all editor mutation tools and undo/redo behavior.
