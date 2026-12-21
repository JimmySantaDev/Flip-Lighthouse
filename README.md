# Lighthouse for the Miyoo Flip

Banjo-Kazooie as a native port, set up for the Miyoo Flip running JimmyOS or Zlyme. The release zip copies straight onto the SD card. No game data is included: you add your own ROM.

## Install

1. Download `Flip-Lighthouse.zip` from the latest release.
2. Unzip it onto the root of the Flip's main SD card. It adds `Roms/Ports (PORTS)/Banjo-Kazooie.sh` and the `lighthouse` folder.
3. Copy your ROM into `Roms/Ports (PORTS)/lighthouse/baseroms/`. Your Banjo-Kazooie ROM as a .z64 file: USA v1.0, USA v1.1, Japan or PAL. Convert a .n64 copy to .z64 first.
4. On the Flip, open Ports and start **Banjo-Kazooie**. The first start builds `bk.o2r` from the ROM, which takes a few minutes. When it asks "Run Lighthouse?", choose No and the game restarts by itself.

Unzipping a newer release over the card replaces the launcher, the game and `lighthouse.cfg.json`. It leaves your ROM and saves alone, and `bk.o2r` is rebuilt when the game needs it.

## Flip settings

| Setting | Value | Why |
| --- | --- | --- |
| Frame rate | 30 | The port's default matches 60 Hz, too heavy for the RK3566 |
| VSync | On | No tearing |
| Anti-aliasing | Off | Saves GPU time |
| Texture filter | Linear | Cheapest smooth filter |
| Menu at start | Closed | The game starts straight away |

On Zlyme the launcher asks for the CPU class Zlyme gives its N64 emulators (1104 MHz minimum instead of the 648 MHz Ports default), so 3D scenes don't stutter while the CPU speeds up. The Flip returns to its normal class when you leave the game.

## Controls

| Flip | Game |
| --- | --- |
| A | Jump |
| B | Attack |
| L2 | Crouch (Z) |
| R2 | Center the camera (R) |
| L1 | L |
| Right stick | C buttons |
| D-pad | D-pad |
| Start | Start |
| Select | Settings menu |
| Menu + Start | Quit to the Flip menu |

## How this repo works

`port.lock` pins the PortMaster Multiverse build by URL and SHA-256. `files/` holds the Flip launcher and settings. `build.py` downloads the pin, checks it, drops the x86_64 builds and writes the SD card zip. `names.txt` sets the game's name on the Flip's Ports list and its box art. Publishing a release on GitHub, such as `v1`, builds the zip in GitHub Actions and attaches it to the release.

The port itself is by [HarbourMasters](https://github.com/HarbourMasters/Lighthouse), packaged for handhelds by the [PortMaster](https://portmaster.games) team. This repo only adds the Flip setup.
