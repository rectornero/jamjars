#!/usr/bin/env python3
"""Build the offline PC app of the Night Scene Maker.

Inlines every asset of index.html (art, sounds, fonts) as data URIs into one HTML file,
adds a Windows launcher and a README, and zips them. No network, no Claude needed.
Usage: python3 build_offline.py OUT_DIR
"""
import base64, pathlib, re, sys, zipfile

HERE = pathlib.Path(__file__).resolve().parent
MIME = {".webp": "image/webp", ".png": "image/png", ".wav": "audio/wav", ".ttf": "font/ttf"}
NAME = "Night Scene Maker"
HTML = "night-scene-maker.html"

LAUNCHER = r"""@echo off
rem Opens the Night Scene Maker in its own window. Everything is inside the HTML file: no internet needed.
set "U=file:///%~dp0night-scene-maker.html"
reg query "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\msedge.exe" >nul 2>&1 && (start "" msedge --app="%U%" & exit /b)
reg query "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\msedge.exe" >nul 2>&1 && (start "" msedge --app="%U%" & exit /b)
reg query "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\chrome.exe" >nul 2>&1 && (start "" chrome --app="%U%" & exit /b)
reg query "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\chrome.exe" >nul 2>&1 && (start "" chrome --app="%U%" & exit /b)
start "" "%~dp0night-scene-maker.html"
"""

README = """Night Scene Maker (offline)
===========================

Double-click "Night Scene Maker.cmd". It opens the maker in its own window (Edge or Chrome app mode).
You can also double-click night-scene-maker.html to open it in any browser.

Everything is inside night-scene-maker.html: Aria's test night, the game's thud, sea and bell, and the fonts.
It never goes online and does not need Claude. Your settings and the pictures you load stay on this PC
(browser storage for that file). Moving the file to another folder starts it fresh, so use
"Save scene file" to keep a scene, and "Open scene file" to load it again.

  - Play, From the start, Skip to morning, and click the strip to jump in time.
  - Heart spawn points: drag them on the picture, or type their numbers.
  - Copy prompt: gives the scene as text you can paste to Claude to put it in the game.
    The scene file holds the same settings as JSON.

Fonts: Caveat, Nunito and Cinzel, SIL Open Font License (see OFL-*.txt).
"""


def data_uri(p: pathlib.Path) -> str:
    return "data:%s;base64,%s" % (MIME[p.suffix], base64.b64encode(p.read_bytes()).decode())


def build(out: pathlib.Path) -> pathlib.Path:
    src = (HERE / "index.html").read_text(encoding="utf-8")
    used = sorted(set(re.findall(r"assets/[A-Za-z0-9_.-]+\.(?:webp|png|wav|ttf)", src)))
    for ref in used:
        src = src.replace(ref, data_uri(HERE / ref))
    assert "assets/" not in src, "an asset was left out"
    out.mkdir(parents=True, exist_ok=True)
    zpath = out / "night-scene-maker-offline.zip"
    with zipfile.ZipFile(zpath, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr(f"{NAME}/{HTML}", src)
        z.writestr(f"{NAME}/{NAME}.cmd", LAUNCHER.replace("\n", "\r\n"))
        z.writestr(f"{NAME}/README.txt", README.replace("\n", "\r\n"))
        for lic in sorted((HERE / "assets").glob("OFL-*.txt")):
            z.write(lic, f"{NAME}/{lic.name}")
    (out / HTML).write_text(src, encoding="utf-8")
    return zpath


if __name__ == "__main__":
    print(build(pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else "/tmp/nsm-offline")))
