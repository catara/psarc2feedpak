#!/usr/bin/env bash
# ==============================================================================
# Script:      setup-and-build-psarc2feedpak.sh
# Author:      catara&gemini.app
# VersionFmt:  v0.1.b#.<date>
# Description: Installs Homebrew dependencies, configures Python 3.12 + Tk venv,
#              builds standalone psarc2feedpak.app via PyInstaller, installs it
#              to /Applications, logs a unique v0.1.b#.<date> entry in
#              MACOS_BUILD_AND_WORKFLOW.md, and launches the app with --run.
# ==============================================================================
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_NAME="psarc2feedpak"
AUTHOR="catara&gemini.app"
LOG_FILE="$REPO_DIR/MACOS_BUILD_AND_WORKFLOW.md"
LAUNCHER_PY="/tmp/run_psarc2feedpak_gui.py"
SPEC_FILE="/tmp/psarc2feedpak.spec"

RUN_APP=false
POSITIONAL_ARGS=()
for arg in "$@"; do
  case "$arg" in
    --run|—run|-r)
      RUN_APP=true
      ;;
    *)
      POSITIONAL_ARGS+=("$arg")
      ;;
  esac
done
set -- "${POSITIONAL_ARGS[@]+"${POSITIONAL_ARGS[@]}"}"
BUILD_NOTE="${1:-Automated rebuild via setup-and-build-psarc2feedpak.sh}"

cd "$REPO_DIR"

# Compute next unique build version: v0.1.b#.<date>
PREV_BUILD_NUM="$(grep -oE 'v0\.1\.b[0-9]+' "$LOG_FILE" 2>/dev/null | sed 's/v0\.1\.b//' | sort -n | tail -n 1 || true)"
PREV_BUILD_NUM="${PREV_BUILD_NUM:-0}"
NEXT_BUILD_NUM="$((PREV_BUILD_NUM + 1))"
BUILD_DATE="$(date '+%Y-%m-%d_%H:%M:%S')"
BUILD_VERSION="v0.1.b${NEXT_BUILD_NUM}.${BUILD_DATE}"

echo "=================================================================="
echo " Building $APP_NAME — $BUILD_VERSION (Author: $AUTHOR)"
echo "=================================================================="

echo "[1/5] Installing Homebrew dependencies (python@3.12, python-tk@3.12, ffmpeg, vgmstream)..."
brew install python@3.12 python-tk@3.12 ffmpeg vgmstream

echo "[2/5] Recreating virtual environment with Homebrew Python 3.12..."
rm -rf .venv build dist
/opt/homebrew/bin/python3.12 -m venv .venv
source .venv/bin/activate

python -m pip install --upgrade pip
python -m pip install --no-build-isolation --no-deps . 2>/dev/null || python -m pip install construct cryptography
python -m pip install pyinstaller

echo "[3/5] Detecting Tcl/Tk library paths..."
TCL_TK_INFO="$(python - << 'PY'
import tkinter as tk
r = tk.Tk()
print(r.tk.eval("set tcl_library"))
print(r.tk.eval("set tk_library"))
r.destroy()
PY
)"
TCL_DIR="$(echo "$TCL_TK_INFO" | sed -n '1p')"
TK_DIR="$(echo "$TCL_TK_INFO" | sed -n '2p')"
echo "  TCL_DIR=$TCL_DIR"
echo "  TK_DIR=$TK_DIR"

echo "[4/5] Writing launcher and PyInstaller spec..."
cat << 'PYEOF' > "$LAUNCHER_PY"
import os
import sys

homebrew_bin = "/opt/homebrew/bin"
if os.path.isdir(homebrew_bin):
    os.environ["PATH"] = homebrew_bin + os.pathsep + os.environ.get("PATH", "")

if getattr(sys, "frozen", False) and hasattr(sys, "_MEIPASS"):
    tcl_sub = os.path.join(sys._MEIPASS, "tcl")
    tk_sub = os.path.join(sys._MEIPASS, "tk")
    if os.path.isdir(tcl_sub):
        os.environ["TCL_LIBRARY"] = tcl_sub
    if os.path.isdir(tk_sub):
        os.environ["TK_LIBRARY"] = tk_sub

import psarc2feedpak.gui as gui_mod
gui_mod.main()
PYEOF

cat << EOF > "$SPEC_FILE"
# -*- mode: python ; coding: utf-8 -*-
from PyInstaller.utils.hooks import collect_all

tk_datas, tk_binaries, tk_hiddenimports = collect_all("tkinter")

datas = tk_datas + [
    ("$REPO_DIR/psarc2feedpak", "psarc2feedpak"),
    (r"$TCL_DIR", "tcl"),
    (r"$TK_DIR", "tk"),
]
binaries = tk_binaries
hiddenimports = tk_hiddenimports + [
    "psarc2feedpak",
    "psarc2feedpak.gui",
    "psarc2feedpak.convert",
    "psarc2feedpak.audio",
    "psarc2feedpak.crypto",
    "psarc2feedpak.psarc",
    "psarc2feedpak.sng",
    "psarc2feedpak.settings",
]

a = Analysis(
    ["$LAUNCHER_PY"],
    pathex=["$REPO_DIR"],
    binaries=binaries,
    datas=datas,
    hiddenimports=hiddenimports,
    hookspath=[],
    hooksconfig={},
    runtime_hooks=[],
    excludes=[],
    noarchive=False,
)
pyz = PYZ(a.pure)

exe = EXE(
    pyz,
    a.scripts,
    [],
    exclude_binaries=True,
    name="$APP_NAME",
    debug=False,
    bootloader_ignore_signals=False,
    strip=False,
    upx=False,
    console=False,
    disable_windowed_traceback=False,
    argv_emulation=False,
    target_arch=None,
    codesign_identity=None,
    entitlements_file=None,
)
coll = COLLECT(
    exe,
    a.binaries,
    a.datas,
    strip=False,
    upx=False,
    name="$APP_NAME",
)
app = BUNDLE(
    coll,
    name="$APP_NAME.app",
    icon=None,
    bundle_identifier="com.carelesshangman.psarc2feedpak",
)
