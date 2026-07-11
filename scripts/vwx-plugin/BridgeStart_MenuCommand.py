import os
import sys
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

jobs_dir = os.path.join(plugin_dir, "ipc", "jobs")
pending_jobs = glob.glob(os.path.join(jobs_dir, "*.json"))

importlib.reload(vwx_pump)
vwx_pump.pump_all()

if not pending_jobs:
    vs.AlrtDialog("VWX MCP: conexao OK. Bridge Start esta ativo.")
