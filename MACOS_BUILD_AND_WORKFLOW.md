# psarc2feedpak — macOS Apple Silicon Build & Workflow Guide

* **Author:** `catara&gemini.app`
* **Build Script:** `setup-and-build-psarc2feedpak.sh`
* **Version Format:** `v0.1.b#.<date>`
* **Target Hardware & OS:** Apple Silicon (`arm64`) running **macOS 27.2.1**

---

## 1. Overview & Setup

This setup packages **`carelesshangman/psarc2feedpak`** natively for Apple Silicon macOS across all three entry points:
1. **Python Module:** `python -m psarc2feedpak.gui` (inside `.venv` backed by Homebrew Python 3.12 + `python-tk@3.12`)
2. **CLI Tool:** `python -m psarc2feedpak /path/to/song_p.psarc`
3. **Standalone macOS `.app`:** `/Applications/psarc2feedpak.app` (bundled with PyInstaller, Tcl/Tk 9.1 libraries, and `/opt/homebrew/bin` on `PATH` for `ffmpeg` and `vgmstream`)

---

## 2. Quick Start

```zsh
cd /Users/ladmin/psarc2feedpak
chmod +x setup-and-build-psarc2feedpak.sh
./setup-and-build-psarc2feedpak.sh
| `v0.1.b1.2026-12-06_04:49:09` | 2026-12-06 04:49 | `catara&gemini.app` | Built and installed /Applications/psarc2feedpak.app with bundled Tcl/Tk 9.1 and Homebrew PATH. |
