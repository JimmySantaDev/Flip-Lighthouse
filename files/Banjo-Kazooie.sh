#!/bin/bash
# JimmyOS launcher for Lighthouse (Banjo-Kazooie) on the Miyoo Flip.
# Based on the PortMaster Multiverse launcher (2026-11-30). Changes: no LÖVE
# settings screen or extract app (the Flip settings ship in
# lighthouse.cfg.json), and the messages say where the ROM goes.

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

source $controlfolder/control.txt
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

# Zlyme starts ports in its light CPU class (648 MHz floor). This is a 3D
# game, so ask for the class Zlyme gives its N64 emulators (1104 MHz floor).
# NextUI goes back to its own class on exit. Other firmwares skip this.
command -v zlyme-governor >/dev/null 2>&1 && zlyme-governor emu n64 >/dev/null 2>&1

GAMEDIR="/$directory/ports/lighthouse"
BINARY="Lighthouse.${DEVICE_ARCH}"

export LD_LIBRARY_PATH="$GAMEDIR/libs.${DEVICE_ARCH}":$LD_LIBRARY_PATH
export SDL_GAMECONTROLLERCONFIG=$sdl_controllerconfig

cd "$GAMEDIR"
: > "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1
$ESUDO chmod +x "$GAMEDIR/$BINARY"

# Start in the game with the menu closed.
sed -i 's/"Menu": *1/"Menu": 0/' lighthouse.cfg.json

# Unpack the ROM extractor's data once. Lighthouse reads it from the game folder.
if [ -f "$GAMEDIR/assets/extractor.zip" ]; then
  if unzip -oq "$GAMEDIR/assets/extractor.zip" -d "$GAMEDIR"; then
    rm -f "$GAMEDIR/assets/extractor.zip"
  else
    pm_message "Could not unpack the extractor. Unzip this port onto the card again."
    sleep 8
    pm_finish
    exit 1
  fi
fi

# Lighthouse converts the ROM itself when it is given one.
ROMS=()
if [ ! -f bk.o2r ]; then
  for rom in "$GAMEDIR/baseroms/"*.z64; do
    [ -f "$rom" ] && ROMS+=("$rom")
  done
  if [ ${#ROMS[@]} -eq 0 ]; then
    pm_message "Banjo-Kazooie needs its ROM. Copy it to Roms/Ports (PORTS)/lighthouse/baseroms on the SD card."
    sleep 8
    pm_finish
    exit 0
  fi
  pm_message "Building the game data from your ROM. This takes a few minutes. When it asks Run Lighthouse?, choose No: the game restarts by itself."
  sleep 4
fi

$GPTOKEYB "$BINARY" -c "lighthouse.gptk" &
pm_platform_helper "$BINARY" >/dev/null
./$BINARY "${ROMS[@]}"

rm -rf "$GAMEDIR/tmp" "$GAMEDIR/logs/"
pm_finish
