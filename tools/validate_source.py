from pathlib import Path
import re
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
ADDON = ROOT / "GodotAI_Bridge/addons/godot_ai_bridge"
GDS = ADDON / "scripts/mcp_server.gd"
if not GDS.exists():
    raise SystemExit("Missing core MCP server source")
source = GDS.read_text(encoding="utf-8")
section = source[source.find("func _tools"):source.find("func _call_tool")]
tools = re.findall(r'"name":"([a-zA-Z0-9_]+)"', section)
dispatch = set(re.findall(r'^\s*"([a-zA-Z0-9_]+)"\s*:', source, re.M))
missing = sorted(set(tools) - dispatch)
if len(tools) != len(set(tools)) or missing:
    raise SystemExit(f"Invalid tool definitions; missing handlers: {missing}")
ET.parse(ROOT / "AndroidCompanion/app/src/main/AndroidManifest.xml")
for path in [ADDON / "plugin.cfg", ADDON / "plugin.gd", GDS,
             ROOT / "AndroidCompanion/settings.gradle",
             ROOT / "AndroidCompanion/app/build.gradle",
             ROOT / "AndroidCompanion/app/src/main/java/com/mohannd/godotaibridge/TunnelService.kt"]:
    if not path.exists():
        raise SystemExit(f"Missing source: {path}")
print(f"PASS: {len(tools)} MCP tools have dispatch cases")
print("PASS: Android manifest XML parses")
print("PASS: Android Gradle project files exist")
print("NOTE: structural checks only; no Godot/Kotlin compile or device test")
