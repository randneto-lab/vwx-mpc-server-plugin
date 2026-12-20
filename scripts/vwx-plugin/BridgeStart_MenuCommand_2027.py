"""Entry point for a Vectorworks 2027 Python menu command."""

import os
import sys
from importlib import reload

import vs


def main():
    if vs.GetVersion()[0] != 32:
        raise RuntimeError("VWX Bridge Start 2027 requires Vectorworks 2027.")
    plugin_dir = os.path.join(
        os.environ["APPDATA"], "Nemetschek", "Vectorworks", "2027",
        "Plug-ins", "VWX-MCP",
    )
    if not os.path.isfile(os.path.join(plugin_dir, "commands.py")):
        raise RuntimeError("Install the Vectorworks 2027 bridge commands first.")
    if plugin_dir not in sys.path:
        sys.path.insert(0, plugin_dir)

    import vwx_pump

    reload(vwx_pump).pump_all()
    vs.Message("VWX Bridge 2027 | fila processada")


main()
