# psarc2feedpak - macOS Apple Silicon Build, Features and Version Control Guide

* **Upstream Repository:** `https://github.com/carelesshangman/psarc2feedpak`
* **Fork Repository:** `https://github.com/catara/psarc2feedpak` (`catara's fork`)
* **Author:** `catara&gemini.app`
* **Build Script:** `setup-and-build-psarc2feedpak.sh`
* **Build Version Format:** `b0.1.<build#>.<date&time>` (header and About display: `v0.3.3 · catara's b0.1.b#`)
* **Target Hardware and OS:** Apple Silicon (`arm64`) running **macOS 27.2.1**

---

## 1. Features and Enhancements

1. **Standalone macOS `.app` Compilation (`setup-and-build-psarc2feedpak.sh`):**
   * Configures a `.venv` using Homebrew Python 3.12 (`python-tk@3.12`), bundles Tcl/Tk 9.1 libraries, puts `/opt/homebrew/bin` on `PATH` for `ffmpeg` and `vgmstream`, compiles `psarc2feedpak.app` via PyInstaller (`arm64`), and installs it to `/Applications/psarc2feedpak.app`.
2. **Direct File Loading via CLI (`-i` / `--input` and Positional `.psarc`):**
   * Parses `-i` / `--input` flags and positional `.psarc` paths in `psarc2feedpak/gui.py` (`_parse_input_psarcs` and `App.add_files`), populating the **SONGS** list automatically on startup without clicking or pasting.
3. **`DLCBuilder` Post-Build Handoff:**
   * Integrates with `catara/Rocksmith2014.NET` (`ReleasePackageBuilder.fs`) so building a CDLC release opens `/Applications/psarc2feedpak.app` with the generated PC `.psarc` (`*_p.psarc`) passed via `--args -i`.
4. **Fork Info and Build Version in GUI:**
   * Shows `v0.3.3 · catara's b0.1.b#` next to the title and renders a `catara's fork` box with the build version and a clickable `https://github.com/catara/psarc2feedpak` link in Settings/About.

---

## 2. Version Control and Build Workflow

```zsh
cd /Users/ladmin/psarc2feedpak
chmod +x setup-and-build-psarc2feedpak.sh
./setup-and-build-psarc2feedpak.sh --run

---

## 3. Last Build Info and Build Version History

* **Last Build:** `b0.1.2.2026-12-06_22:41:05`

| Build # | Build Version | Date and Time | Author | Changes / Summary |
| :--- | :--- | :--- | :--- | :--- |
| `1` | `b0.1.1.2026-12-06_04:49:09` | 2026-12-06 04:49:09 | `catara&gemini.app` | Initial macOS `.app` build setup, Tcl/Tk 9.1 bundling, and Homebrew `PATH`. |
| `2` | `b0.1.2.2026-12-06_22:41:05` | 2026-12-06 22:41:05 | `catara&gemini.app` | Added `-i` / `--input` and positional `.psarc` CLI auto-load in `psarc2feedpak/gui.py`. |
