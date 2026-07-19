$ErrorActionPreference = "Stop"

$mcpHome = Join-Path $env:USERPROFILE ".local\share\vwx-mcp"
$pythonExe = Join-Path $mcpHome ".venv\Scripts\python.exe"
$serverPy = Join-Path $mcpHome "vwx_mcp_server.py"

if (-not (Test-Path $pythonExe)) {
    throw "vwx-mcp is not installed locally yet. Run scripts\install-local.ps1 first."
}

# Resolve the claude CLI: plain `claude` may not be on PATH (e.g. when Claude
# Code is only installed via the desktop app, under
# %APPDATA%\Claude\claude-code\<version>\claude.exe).
$claudeCmd = Get-Command claude -ErrorAction SilentlyContinue
if ($claudeCmd) {
    $claudeExe = $claudeCmd.Source
} else {
    $claudeExe = Get-ChildItem "$env:APPDATA\Claude\claude-code\*\claude.exe" -ErrorAction SilentlyContinue |
        Sort-Object VersionInfo.FileVersion -Descending | Select-Object -First 1 -ExpandProperty FullName
}
if (-not $claudeExe) {
    throw "Could not find the claude CLI (checked PATH and %APPDATA%\Claude\claude-code\*\claude.exe)."
}

# .mcp.json is registered once per Claude Code session start, and the
# desktop app has a known bug expanding ${VAR} inside the env block
# (anthropics/claude-code#40372), so this script registers the server with
# already-resolved absolute paths via `claude mcp add` instead of relying on
# plugin auto-discovery of .mcp.json (which also hits anthropics/claude-code#15308
# when Claude Code is launched with --plugin-dir).
& $claudeExe mcp remove vwx-mcp-claude -s local 2>$null | Out-Null

& $claudeExe mcp add vwx-mcp-claude -s local `
    -e DESKTOP_HOST=127.0.0.1 `
    -e VWX_MCP_PORT=9878 `
    -e MCP_TRANSPORT=stdio `
    -e VWX_TOOLSET=full `
    -- $pythonExe $serverPy

Write-Host ""
Write-Host "Registered. Verify with: claude mcp list"
Write-Host "Restart Claude Code once so this session picks up the new server."
