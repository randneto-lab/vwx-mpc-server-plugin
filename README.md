# VWX MCP Server

Vectorworks 2026 MCP server package for Codex.

This plugin captures the workflow developed locally:

- MCP server using `VWX_TRANSPORT=file`.
- No modal TCP bridge window required for day-to-day use.
- Vectorworks menu command `VWX Bridge Start` drains MCP jobs through `vwx_pump.py`.
- `Ctrl+Shift+B` can be used as the automatic trigger.
- Legacy TCP bridge is included only as a fallback.

## Contents

- `.claude-plugin/plugin.json` - Claude Code plugin manifest.
- `.codex-plugin/plugin.json` - Codex plugin manifest.
- `.mcp.json` - MCP server declaration, shared by both plugin manifests.
- `scripts/mcp-server/` - FastMCP Vectorworks server.
- `scripts/vwx-plugin/` - Vectorworks-side Python files.
- `scripts/bridge/vwx-mcp.bat` - Windows launcher.
- `scripts/install-local.ps1` - local installer for this machine layout.
- `scripts/register-claude-mcp.ps1` - registers the server with Claude Code directly (see below, why this is needed).
- `scripts/register-codex-mcp.ps1` - registers the server with Codex directly.
- `skills/vwx-mcp-server/SKILL.md` - usage instructions for both.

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
5. Run `C:\Users\Elson\bridge\vwx-mcp.bat` once (or just trigger `VWX Bridge Start`
   in Vectorworks — since v0.2.0 it auto-launches the server if it isn't already up).

### Register with each AI tool

Both `.claude-plugin/plugin.json` and `.codex-plugin/plugin.json` point at
`.mcp.json` so a tool that auto-discovers plugin MCP servers can pick this up
on its own. In practice that auto-discovery is unreliable on both sides right
now (a known Claude Code bug drops inline/plugin `mcpServers` when loaded via
`--plugin-dir`: anthropics/claude-code#15308, and the desktop app has a
separate bug not expanding `${VAR}` in the config: anthropics/claude-code#40372).
So the dependable path is to register the server directly with each tool once:

```powershell
scripts\register-claude-mcp.ps1
scripts\register-codex-mcp.ps1
```

Each script registers vwx-mcp as a **stdio** server — the AI tool spawns its
own private copy of `vwx_mcp_server.py` as a subprocess, owned by that tool's
own session. This is why Claude and Codex can stay open and connected to
Vectorworks **at the same time**: neither depends on the other, and neither
depends on the shared HTTP server on `:8082` being up. You can freely switch
which one you're actively prompting without reconnecting anything.

### Known limitation: one restart after (re)registering

MCP servers are read once, when the AI tool's session process starts. If you
just ran the register scripts for the first time, or changed the command/env,
restart that tool once (fully quit and reopen — closing just the window may
resume the same underlying process without rereading config). After that
first restart it keeps working across normal use without further restarts,
since each tool owns its own server subprocess from then on.

### Optional: shared HTTP server for other tools

`scripts/bridge/vwx-mcp.bat` also starts a plain **http** MCP server at
`http://127.0.0.1:8082/mcp`. Claude and Codex don't need it once registered
via the scripts above, but it's there for any other MCP-capable tool (e.g.
Gemini CLI, or a browser-based MCP client) that would rather connect over
HTTP than spawn its own subprocess — just point it at that URL. Vectorworks'
`VWX Bridge Start` command auto-starts this server if it isn't already
running, so it self-heals whenever the bridge is triggered from Vectorworks.

## Working Notes

The file-IPC workflow is stable for single execution jobs and avoids locking the Vectorworks UI.

Known modeling limits from testing:

- Wall joins through `vs.JoinWalls` do not always reproduce manual Wall Join Tool behavior, especially T joins.
- Real wall-hosted doors/windows require resources or PIOs configured for wall insertion. Simple 2D symbols inserted with `AddSymToWall` are not equivalent to manual Resource Manager insertion.
- True slabs can be created with `CreateSlab` or `SlabFromPoly`; extrudes should only be fallback geometry.
- Real 3D furniture should be imported/used from Vectorworks Resource Manager libraries, not hand-drawn placeholder symbols.

## GitHub

https://github.com/randneto-lab/vwx-mpc-server-plugin
