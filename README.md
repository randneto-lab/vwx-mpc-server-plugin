# VWX MCP Server

Vectorworks MCP server package for Codex, with separate Windows setups for 2026 and 2027.

## Vectorworks 2027

The 2027 setup uses its own file queue and a `vectorworks2027` Codex
connection over stdio, with no HTTP listener or console window. Open
Vectorworks 2027 once, then run from the repository root:

```powershell
.\scripts\install-2027.ps1 -RegisterCodex
```

Python and the Codex CLI must be available on PATH. The installer reuses
`commands.py` from a working 2026 bridge and copies `vs_index.json` if
present. To use a different source, pass `-CommandsDirectory`. Use
`-PythonExe` to select a Python executable. Existing destination scripts
are backed up before replacement.

Create or edit the Python menu command **VWX Bridge Start** in Plug-in Manager
using the installed `BridgeStart_MenuCommand_2027.py` under
`%APPDATA%\Nemetschek\Vectorworks\2027\Plug-ins\VWX-MCP`.
Add the command to the workspace through the Workspace Editor. Start a fresh
Codex session, request a read-only check of the active document, then run
**VWX Bridge Start** while the request is pending. Automatic keystroke
injection is disabled for this setup.

## Vectorworks 2026 (legacy setup)

This plugin captures the workflow developed locally:

- MCP server using `VWX_TRANSPORT=file`.
- No modal TCP bridge window required for day-to-day use.
- Vectorworks menu command `VWX Bridge Start` drains MCP jobs through `vwx_pump.py`.
- `Ctrl+Shift+B` can be used as the automatic trigger.
- Legacy TCP bridge is included only as a fallback.

## Contents

- `.codex-plugin/plugin.json` - Codex plugin manifest.
- `.mcp.json` - MCP server declaration.
- `scripts/mcp-server/` - FastMCP Vectorworks server.
- `scripts/vwx-plugin/` - Vectorworks-side Python files.
- `scripts/bridge/vwx-mcp.bat` - Windows launcher.
- `scripts/install-local.ps1` - local installer for this machine layout.
- `skills/vwx-mcp-server/SKILL.md` - Codex usage instructions.

## Install Locally

From PowerShell:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
C:\Users\Elson\plugins\vwx-mcp-server\scripts\install-local.ps1
```

Then in Vectorworks:

1. Create or update a Python menu command named `VWX Bridge Start`.
2. Use the code from:
   `%APPDATA%\Nemetschek\Vectorworks\2026\Plug-ins\VWX-MCP\BridgeStart_MenuCommand.py`
3. Add it to a menu, for example `MCP Server > VWX Bridge Start`.
4. Assign `Ctrl+Shift+B`.
5. Run `C:\Users\Elson\bridge\vwx-mcp.bat`.

## Working Notes

The file-IPC workflow is stable for single execution jobs and avoids locking the Vectorworks UI.

Known modeling limits from testing:

- Wall joins through `vs.JoinWalls` do not always reproduce manual Wall Join Tool behavior, especially T joins.
- Real wall-hosted doors/windows require resources or PIOs configured for wall insertion. Simple 2D symbols inserted with `AddSymToWall` are not equivalent to manual Resource Manager insertion.
- True slabs can be created with `CreateSlab` or `SlabFromPoly`; extrudes should only be fallback geometry.
- Real 3D furniture should be imported/used from Vectorworks Resource Manager libraries, not hand-drawn placeholder symbols.

## GitHub

This folder is ready to be placed in a Git repository. Install Git or use a GitHub connector/token to create a remote and push it.
