# VWX MCP Server

Vectorworks 2026 MCP server package for Codex.

This plugin captures the workflow developed locally:

- MCP server using `VWX_TRANSPORT=file`.
- No modal TCP bridge window required for day-to-day use.
- Vectorworks menu command `VWX Bridge Start` drains MCP jobs through `vwx_pump.py`.
- `Ctrl+Shift+B` can be used as the automatic trigger.
- Automatic triggering retries when Windows does not transfer focus to Vectorworks in time.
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

The Windows trigger waits for Vectorworks to own the foreground window and retries
unclaimed jobs at increasing intervals. The Vectorworks command dispatcher also
uses the six-parameter VW 2026 `SetView` signature for named 3D views, avoiding
the `yAngle`/`zAngle` callback error produced by the legacy integer form.

Known modeling limits from testing:

- Wall joins through `vs.JoinWalls` do not always reproduce manual Wall Join Tool behavior, especially T joins.
- Real wall-hosted doors/windows require resources or PIOs configured for wall insertion. Simple 2D symbols inserted with `AddSymToWall` are not equivalent to manual Resource Manager insertion.
- True slabs can be created with `CreateSlab` or `SlabFromPoly`; extrudes should only be fallback geometry.
- Real 3D furniture should be imported/used from Vectorworks Resource Manager libraries, not hand-drawn placeholder symbols.

## GitHub

This folder is ready to be placed in a Git repository. Install Git or use a GitHub connector/token to create a remote and push it.
