# Linux Force Feedback for Farming Simulator 25

Real force feedback for steering wheels when you play FS25 on Linux with Steam and Proton.

*Deutsche Anleitung: [README.de.md](README.de.md)*

You need **both parts**:

| Part | What it does |
|---|---|
| `FS25_LinuxFFB.zip` (mod) | Reads what your vehicle is doing and adds the settings menu |
| `ls25-ffb` (Linux program) | Turns this into forces and sends them to your wheel |

FS25 does not let mods control a wheel directly. That is why the small program is needed. It waits in the background and only becomes active while you drive.

**This is a beta version.** Tested so far: MOZA R5 Pro, EndeavourOS (Arch), Proton 11. Other wheels should work if their Linux driver supports spring and constant force. Please report your results.

## Install

**1. Install python-evdev**

| System | Command |
|---|---|
| Arch, EndeavourOS, Manjaro | `sudo pacman -S python-evdev` |
| Debian, Ubuntu, Mint | `sudo apt install python3-evdev` |
| Fedora | `sudo dnf install python3-evdev` |

**2. Download `fs25-linux-ffb-….zip`** from [Releases](../../releases) (not "Code > Download ZIP"). **Unpack it, open a terminal in that folder and run**

```bash
python3 ls25-ffb --install
```

The game must be closed. This copies the mod into the game, installs the program and starts it in the background from now on. It also tells you if your wheel was found. **You do not have to change anything in Steam.**

**3. Start the game**, activate the mod "Linux Force Feedback" when you load your savegame, get into a vehicle and drive.

For an update, download the new version and do step 2 again. Your settings are kept.

## Settings

In the game: **Settings > General**, section **Force Feedback (Linux)** near the bottom. Changes are saved automatically. Forces are off while the menu is open, so close it to feel the change.

![Settings menu in the game, shown in German](docs/menu-de.png)

*The menu is shown in German here. It is available in 16 languages.*

| Setting | Default | What it does |
|---|---|---|
| Force feedback | On | Turns all forces on or off |
| Overall strength | 35 % | Every other force is multiplied by it |
| Centering while driving | 60 % | Pull to the centre, grows with speed, weaker on fields and snow |
| Centering at standstill | 8 % | Pull to the centre while standing |
| Steering weight | 30 % | Resistance while turning the wheel |
| Weight with engine off | 70 % | Heavy steering without power assist |
| Bumps | 60 % | Jerks when the left and right wheels move differently |
| Impacts | 60 % | Jolt on collisions and hard landings |
| Rough ground | 30 % | Fine shaking, strongest on fields |
| Engine vibration | 12 % | Vibration of the running engine |
| Invert bumps | Off | Only if bumps pull in the wrong direction |

Example: 60 % centering at 35 % overall strength gives 21 % of the maximum force of your wheel.

### Finding your settings in five steps

1. **Wheel software first.** Turn off extra spring, damper and friction there (for MOZA: in Boxflat). Otherwise they are added to the forces of this mod.
2. **Overall strength.** Start low and drive on a road. Go up in steps of 5 % until it feels right. Strong direct drive wheels need less, small belt or gear driven wheels usually need more.
3. **Centering and weight.** Does the wheel swing left and right by itself? Less centering or more steering weight. Does it feel dead? The other way round.
4. **Bumps and rough ground.** Drive across a field. If your arms get tired, lower both. If you feel nothing, raise bumps first.
5. **Engine vibration.** Set it last, standing with the engine running. It should be noticeable, not annoying.

Change only one setting at a time.

## Problems

| Problem | Solution |
|---|---|
| No force at all | `journalctl --user -u ls25-ffb -n 20` shows what the program is doing and what is missing |
| It stays at "waiting for the game" | Is the mod activated in the savegame? Are you sitting in a vehicle with the menu closed? |
| "game not found" | Start the game once and install again. If that does not help: `LS25_FFB_DATA="/full/path/modSettings/FS25_LinuxFFB.txt" python3 ls25-ffb --install` |
| "no force feedback wheel found" | Your wheel needs a Linux driver with force feedback. Your user must be allowed to use the device |
| Wrong wheel | `LS25_FFB_WHEEL=/dev/input/by-id/...-event-joystick python3 ls25-ffb --install` |
| Wheel behaves strangely | Turn off the force feedback of the game: `<forceFeedback enable="false"/>` in `game.xml` |
| Check without moving the wheel | `~/.local/bin/ls25-ffb --test` shows data and forces |

Messages of the mod are in the game log: `log.txt` in the FarmingSimulator2025 folder. Search for `LinuxFFB`.

### For experts: Steam launch option instead of the background program

If you want the program to run only together with the game, turn off the automatic start with `systemctl --user disable --now ls25-ffb` and set this launch option in Steam (replace `YOURNAME`):

```
/home/YOURNAME/.local/bin/ls25-ffb -- %command%
```

## Safety

- A direct drive wheel can pull hard and hurt your hands. Start with low strength and hold it firmly.
- Keep children and pets away from the wheel while the game is running.
- Forces are meant to stop when the game is in a menu, frozen or closed. Do not rely on it. Keep the off switch of your wheel within reach.
- Use at your own risk.

## Build it yourself

`python3 build.py` creates the mod and the download package in `dist/`.

## Uninstall

Close the game and run this. It removes the mod, its settings and the program:

```bash
~/.local/bin/ls25-ffb --uninstall
```

## Credits

By Punt27, developed with the help of Claude (AI). MIT license, see `LICENSE`.

Based on the idea and message design of [FS22_WheelFFB](https://github.com/egeSlop/FS22_WheelFFB) and [ffb-server](https://github.com/egeSlop/ffb-server) by egeSlop (MIT license, see `LICENSE_FS22_WheelFFB.txt`). The wheel picture comes from FS22_WheelFFB and was changed.

Not affiliated with GIANTS Software or MOZA.
