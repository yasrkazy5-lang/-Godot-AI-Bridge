from pathlib import Path
import re
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
GDS = ROOT / "GodotAI_Bridge/addons/godot_ai_bridge/scripts/mcp_server.gd"
if not GDS.exists():
    raise SystemExit(f"Missing core MCP server source: {GDS}")
source = GDS.read_text(encoding="utf-8")
tools = re.findall(r'_add_tool\(tools,\s*"([^"]+)"', source)
handlers = set(re.findall(r'^\s*"([a-zA-Z0-9_]+)"\s*:', source, re.M))
missing = sorted(set(tools) - handlers)
if len(tools) != len(set(tools)):
    raise SystemExit("Duplicate MCP tool names found")
if missing:
    raise SystemExit("Tools without dispatch handlers: " + repr(missing))
ET.parse(ROOT / "AndroidCompanion/app/src/main/AndroidManifest.xml")
required = [
    ROOT / "GodotAI_Bridge/addons/godot_ai_bridge/plugin.cfg",
    ROOT / "GodotAI_Bridge/addons/godot_ai_bridge/plugin.gd",
    GDS,
    ROOT / "AndroidCompanion/app/src/main/java/com/mohannd/godotaibridge/TunnelService.kt",
]
for path in required:
    if not path.exists():
        raise SystemExit("Missing expected source: " + str(path))
print(f"PASS: {len(tools)} unique MCP tools have dispatch handlers")
print("PASS: AndroidManifest.xml parses")
print("PASS: expected source files exist")
print("NOTE: structural checks only; no Godot/Kotlin compile or device test")
