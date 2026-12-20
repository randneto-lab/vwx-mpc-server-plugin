[CmdletBinding()]
param([string]$CommandsDirectory, [string]$PythonExe = "python", [switch]$RegisterCodex)

$ErrorActionPreference = "Stop"
$vwRoot = Join-Path $env:APPDATA "Nemetschek\Vectorworks"
$vwHome = Join-Path $vwRoot "2027"
if (-not (Test-Path -LiteralPath $vwHome -PathType Container)) {
    throw "Open Vectorworks 2027 once to initialize its user folder."
}
if (-not $CommandsDirectory) {
    $CommandsDirectory = Join-Path $vwRoot "2026\Plug-ins\VWX-MCP"
}
$commands = Join-Path $CommandsDirectory "commands.py"
if (-not (Test-Path -LiteralPath $commands -PathType Leaf)) {
    throw "Pass -CommandsDirectory with the directory of a working VWX bridge's commands.py."
}
if ($RegisterCodex -and -not (Get-Command codex -ErrorAction SilentlyContinue)) {
    throw "The codex executable is required to register the MCP server."
}
$pluginHome = Join-Path $vwHome "Plug-ins\VWX-MCP"
$serverHome = Join-Path $env:USERPROFILE ".local\share\vwx-mcp-2027"
$venvPython = Join-Path $serverHome ".venv\Scripts\python.exe"
$server = Join-Path $serverHome "vwx_mcp_server.py"
$backupSuffix = ".bak-" + (Get-Date -Format "yyyyMMdd-HHmmss-fff")
function Install-File([string]$Source, [string]$Destination) {
    if ((Resolve-Path -LiteralPath $Source).Path -eq $Destination) { return }
    if (Test-Path -LiteralPath $Destination) {
        Copy-Item -LiteralPath $Destination -Destination ($Destination + $backupSuffix)
    }
    Copy-Item -LiteralPath $Source -Destination $Destination -Force
}

New-Item -ItemType Directory -Force -Path $pluginHome,$serverHome | Out-Null
if (-not (Test-Path -LiteralPath $venvPython)) {
    & $PythonExe -m venv (Join-Path $serverHome ".venv")
    if ($LASTEXITCODE) { throw "Virtual environment creation failed." }
}
& $venvPython -m pip install -r (Join-Path $PSScriptRoot "mcp-server\requirements.txt")
if ($LASTEXITCODE) { throw "MCP dependency installation failed." }
foreach ($name in @("vwx_mcp_server.py", "tool_tags.py", "requirements.txt")) {
    Install-File (Join-Path $PSScriptRoot "mcp-server\$name") (Join-Path $serverHome $name)
}
foreach ($name in @("BridgeStart_MenuCommand_2027.py", "vwx_pump.py")) {
    Install-File (Join-Path $PSScriptRoot "vwx-plugin\$name") (Join-Path $pluginHome $name)
}
Install-File $commands (Join-Path $pluginHome "commands.py")
$index = Join-Path $CommandsDirectory "vs_index.json"
if (Test-Path -LiteralPath $index -PathType Leaf) {
    Install-File $index (Join-Path $pluginHome "vs_index.json")
}

if ($RegisterCodex) {
    & codex mcp add vectorworks2027 --env "MCP_TRANSPORT=stdio" --env "VWX_TRANSPORT=file" --env "VWX_PLUGIN_DIR=$pluginHome" --env "VWX_AUTO_TRIGGER=off" -- $venvPython $server
    if ($LASTEXITCODE) { throw "Codex MCP registration failed." }
}
Write-Output "Vectorworks 2027 scripts: $pluginHome"
Write-Output "Add BridgeStart_MenuCommand_2027.py to the VWX Bridge Start Python menu command."
