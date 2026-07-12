import os
import sys
import socket
import subprocess
import importlib
import glob
import vs

base = os.path.join(
    os.environ.get("APPDATA", ""),
    "Nemetschek",
    "Vectorworks",
    "2026",
    "Plug-ins",
)

for folder_name in ("VWX-MCP", "VW-MCP"):
    plugin_dir = os.path.join(base, folder_name)
    if os.path.isdir(plugin_dir):
        if plugin_dir not in sys.path:
            sys.path.insert(0, plugin_dir)
        break

import vwx_pump

MCP_HOST = "127.0.0.1"
MCP_PORT = 8082
BRIDGE_BAT = os.path.join(os.environ.get("USERPROFILE", ""), "bridge", "vwx-mcp.bat")


def _mcp_server_running():
    s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    s.settimeout(0.3)
    try:
        s.connect((MCP_HOST, MCP_PORT))
        return True
    except Exception:
        return False
    finally:
        s.close()


def _ensure_mcp_server():
    """Auto-start vwx-mcp.bat (the HTTP MCP server) if it's not already up.
    Fires from genuine menu dispatch only, so a Popen here can't block/crash VW."""
    if _mcp_server_running():
        return "already_running"
    if not os.path.isfile(BRIDGE_BAT):
        return "bat_not_found"
    try:
        subprocess.Popen(
            ["cmd.exe", "/c", BRIDGE_BAT],
            cwd=os.path.dirname(BRIDGE_BAT),
            creationflags=subprocess.CREATE_NEW_CONSOLE,
        )
        return "started"
    except Exception as e:
        vwx_pump._log("bridge-start: failed to launch vwx-mcp.bat: %s" % e)
        return "error"


jobs_dir = os.path.join(plugin_dir, "ipc", "jobs")
pending_jobs = glob.glob(os.path.join(jobs_dir, "*.json"))

importlib.reload(vwx_pump)
vwx_pump.pump_all()

mcp_status = _ensure_mcp_server()

if not pending_jobs:
    if mcp_status == "started":
        vs.AlrtDialog("VWX MCP: Bridge Start ativo. Servidor MCP iniciado agora (porta 8082).")
    elif mcp_status == "bat_not_found":
        vs.AlrtDialog("VWX MCP: Bridge Start ativo, mas nao encontrei vwx-mcp.bat em %s" % BRIDGE_BAT)
    elif mcp_status == "error":
        vs.AlrtDialog("VWX MCP: Bridge Start ativo. Falha ao iniciar o servidor MCP automaticamente — inicie manualmente.")
    else:
        vs.AlrtDialog("VWX MCP: conexao OK. Bridge Start esta ativo.")
