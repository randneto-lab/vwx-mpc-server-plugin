$ErrorActionPreference = "Stop"

$pluginRoot = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$userProfile = $env:USERPROFILE
$appData = $env:APPDATA

$mcpHome = Join-Path $userProfile ".local\share\vwx-mcp"
$vwPluginDir = Join-Path $appData "Nemetschek\Vectorworks\2026\Plug-ins\VWX-MCP"
$bridgeDir = Join-Path $userProfile "bridge"

New-Item -ItemType Directory -Force -Path $mcpHome, $vwPluginDir, $bridgeDir | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $vwPluginDir "ipc\jobs"), (Join-Path $vwPluginDir "ipc\results") | Out-Null

Copy-Item -Force -LiteralPath (Join-Path $pluginRoot "scripts\mcp-server\vwx_mcp_server.py") -Destination $mcpHome
Copy-Item -Force -LiteralPath (Join-Path $pluginRoot "scripts\mcp-server\tool_tags.py") -Destination $mcpHome
Copy-Item -Force -LiteralPath (Join-Path $pluginRoot "scripts\mcp-server\requirements.txt") -Destination $mcpHome

Copy-Item -Force -LiteralPath (Join-Path $pluginRoot "scripts\vwx-plugin\BridgeStart_MenuCommand.py") -Destination $vwPluginDir
Copy-Item -Force -LiteralPath (Join-Path $pluginRoot "scripts\vwx-plugin\vwx_pump.py") -Destination $vwPluginDir
Copy-Item -Force -LiteralPath (Join-Path $pluginRoot "scripts\vwx-plugin\commands.py") -Destination $vwPluginDir
Copy-Item -Force -LiteralPath (Join-Path $pluginRoot "scripts\vwx-plugin\vwx_mcp_bridge_tcp_legacy.py") -Destination (Join-Path $vwPluginDir "vwx_mcp_bridge_tcp_legacy.py")

Copy-Item -Force -LiteralPath (Join-Path $pluginRoot "scripts\bridge\vwx-mcp.bat") -Destination $bridgeDir

Write-Host "Installed VWX MCP Server files."
Write-Host "Vectorworks plugin dir: $vwPluginDir"
Write-Host "MCP server dir: $mcpHome"
Write-Host "Launcher: $(Join-Path $bridgeDir 'vwx-mcp.bat')"
Write-Host "Next: create/update the Vectorworks Python menu command 'VWX Bridge Start' and assign Ctrl+Shift+B."
