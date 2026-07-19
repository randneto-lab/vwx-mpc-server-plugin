$ErrorActionPreference = "Stop"

$mcpHome = Join-Path $env:USERPROFILE ".local\share\vwx-mcp"
$pythonExe = Join-Path $mcpHome ".venv\Scripts\python.exe"
$serverPy = Join-Path $mcpHome "vwx_mcp_server.py"
$configPath = Join-Path $env:USERPROFILE ".codex\config.toml"

if (-not (Test-Path $pythonExe)) {
    throw "vwx-mcp is not installed locally yet. Run scripts\install-local.ps1 first."
}
if (-not (Test-Path $configPath)) {
    throw "Codex config.toml not found at $configPath. Run Codex once first so it creates its config."
}

$existing = Get-Content $configPath -Raw
if ($existing -match '\[mcp_servers\.vectorworks\]') {
    Write-Host "config.toml already has a [mcp_servers.vectorworks] block - leaving it untouched."
    Write-Host "Delete that block first if you want this script to rewrite it."
    exit 0
}

# Codex spawns this as its own stdio subprocess per session (like Claude does
# via register-claude-mcp.ps1), so it never depends on the shared HTTP server
# on :8082 staying up.
$block = @"

[mcp_servers.vectorworks]
command = "$($pythonExe -replace '\\','\\\\')"
args = ["$($serverPy -replace '\\','\\\\')"]
cwd = "$($mcpHome -replace '\\','\\\\')"
enabled = true
startup_timeout_sec = 20
tool_timeout_sec = 60

[mcp_servers.vectorworks.env]
DESKTOP_HOST = "127.0.0.1"
VWX_MCP_PORT = "9878"
MCP_TRANSPORT = "stdio"
VWX_TOOLSET = "full"
"@

Add-Content -Path $configPath -Value $block
Write-Host "Appended [mcp_servers.vectorworks] to $configPath"
Write-Host "Restart Codex once so it picks up the new server."
