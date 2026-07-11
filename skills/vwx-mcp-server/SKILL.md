---
name: vwx-mcp-server
description: Use when controlling Vectorworks 2026 through the local VWX MCP Server plugin, especially with file-IPC, Bridge Start, wall/door/window/slab workflows, or troubleshooting the Vectorworks MCP connection.
---

# VWX MCP Server

Use this workflow for Vectorworks 2026:

1. Prefer file-IPC mode over the modal TCP bridge.
2. Ensure the MCP server is launched with:
   - `VWX_TRANSPORT=file`
   - `VWX_AUTO_TRIGGER=hotkey`
   - `VWX_PUMP_HOTKEY=^+b`
3. Ensure Vectorworks has a Python menu command named `VWX Bridge Start`.
4. The menu command must run `BridgeStart_MenuCommand.py` and call `vwx_pump.pump_all()`.
5. Assign `Ctrl+Shift+B` to `VWX Bridge Start`.
6. Use the TCP bridge script only as legacy fallback.

## Modeling Guidance

- For walls, use Vectorworks wall objects and styles where possible.
- For joins, prefer reproducing the user's manual workflow or known-good selected examples. `vs.JoinWalls` can fail for T joins even when the manual Wall Join Tool works.
- For doors/windows, use wall-insertable resources or PIOs configured for wall insertion. Do not treat a free PIO or a simple 2D symbol as equivalent to a Resource Manager insertion.
- For slabs/floors, use `CreateSlab`, `SlabFromPoly`, or `BeginFloor` workflows instead of extrudes when the user asks for parametric BIM objects.
- For furniture and fixtures, prefer existing 3D Resource Manager symbols. If the user has correct examples selected, inspect `GetSymName`, symbol options, records, classes, and placement before generating more instances.

## Useful Local Paths

- MCP server: `%USERPROFILE%\.local\share\vwx-mcp\vwx_mcp_server.py`
- Vectorworks plugin files: `%APPDATA%\Nemetschek\Vectorworks\2026\Plug-ins\VWX-MCP`
- Launcher: `%USERPROFILE%\bridge\vwx-mcp.bat`
