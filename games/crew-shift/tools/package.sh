#!/bin/bash
# Exports Windows + Web and writes a build folder: Play.cmd, zip parts, web zip, screenshot, PITCH.txt.
# usage: tools/package.sh v0.1 /mnt/project-files/jamjars/crew-shift/builds
set -e
V=$1; DEST=$2/$V
cd "$(dirname "$0")/.."
B=../../build
rm -rf $B/crew-shift $B/crew-shift-web; mkdir -p $B/crew-shift $B/crew-shift-web $DEST
godot --headless --path . --export-release "Windows Desktop" $B/crew-shift/CrewShift.exe >/dev/null 2>&1
godot --headless --path . --export-release "Web" $B/crew-shift-web/index.html >/dev/null 2>&1
cp assets/fonts/OFL*.txt assets/fonts/LICENSE-DejaVu.txt $B/crew-shift/
(cd $B/crew-shift && rm -f ../CrewShift-windows.zip && zip -q -9 ../CrewShift-windows.zip CrewShift.exe OFL*.txt LICENSE-DejaVu.txt)
(cd $B/crew-shift-web && rm -f ../CrewShift-web.zip && zip -q -9 ../CrewShift-web.zip *)
rm -f $DEST/CrewShift-windows.zip.part*
split -b 18M -d -a 1 $B/CrewShift-windows.zip $DEST/CrewShift-windows.zip.part
cp $B/CrewShift-web.zip $DEST/
PARTS=$(ls $DEST | grep 'zip.part' | sort | tr '\n' '+' | sed 's/+$//')
printf '@echo off\r\nrem Contrary Quest: Crew Shift %s. Joins the parts, unpacks and starts it.\r\ncd /d "%%~dp0"\r\nif not exist CrewShift.exe (\r\n  copy /b %s CrewShift-windows.zip >nul\r\n  powershell -NoProfile -Command "Expand-Archive -Force CrewShift-windows.zip ."\r\n  del CrewShift-windows.zip\r\n)\r\nstart "" CrewShift.exe\r\n' "$V" "$PARTS" > $DEST/Play.cmd
ls -la $DEST
