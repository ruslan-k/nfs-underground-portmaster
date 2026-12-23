# Need for Speed: Underground — PortMaster (R36S / ArchR Optimized)

Native **ARM (`armhf`)** PortMaster port of **Need for Speed: Underground** (PC v1.4, static recompilation based on [NDRWhun's NFSUG1VITA](https://github.com/NDRWhun) and [manuelpllull's PortMaster port](https://github.com/manuelpllull/nfsu1-recompiled-r36s)), packaged and tuned specifically for **R36S (RK3326 / Mali-G31, 640×480)** running **ArchR / ArcherOS** (Wayland/Sway + PipeWire + `libmali`), while keeping automatic KMSDRM/ALSA fallback compatibility for **dArkOS**, **ROCKNIX**, and **Knulli**.

> **Important:** This repository contains **no copyrighted game files** (`gamedata/` is empty). You must supply your own legally owned Windows PC copy of *Need for Speed: Underground* patched to **v1.4** (no-DVD US or European `Speed.exe`).

---

## Features & R36S / ArchR Optimizations

- **Locked 30.00 FPS at native 640×480 (100% render scale)** on R36S (RK3326 / Mali-G31):
  - Tuned `nfsu.cfg` (`graphics_preset=r36s`, `car_reflection_interval=2`, `gles_static=on`, `gles_pipeline=on`, `gles_early=on`, `gles_spread_deletes=on`, `gles_present_queue=on`, `gles_present_images=3`, `gles_pace_us=33000`, `gles_swap_interval=1`) delivers rock-steady **30.00 FPS** vblank pacing with minimal frame-time spikes.
  - Built-in deterministic AI race benchmark (track 1001, circuit, 3 opponents, Skyline, 640×480 100% scale, CPU @ 1416 MHz):
    - **Default R36S config (30 FPS vblank cap):** `30.00 FPS` (`33.33 ms` avg, `33.27 ms` p50).
    - **Unthrottled (`gles_swap_interval=0`, `gles_pace_us=0`):** **`46.7 FPS`** avg (`21.4 ms` avg, `20.9 ms` p50, `26.2 ms` p90, `~39.0 ms` p99).
- **Out-of-the-box ArchR (64-bit Wayland/Sway + PipeWire + 32-bit `armhf`) support:**
  - Automatically exports `/usr/lib32` paths for 32-bit `armhf` libraries, PipeWire/SPA plugins (`SPA_PLUGIN_DIR`, `PIPEWIRE_MODULE_DIR`), and DRI drivers.
  - Uses `SDL_VIDEODRIVER=wayland` + `MALI_WAYLAND_AFBC=0` (direct scanout on `plane-0`, avoiding Sway GPU composition overhead) and `SDL_AUDIODRIVER=pulseaudio` (`PULSE_LATENCY_MSEC=60`).
  - Automatically switches Sway fullscreen focus from `archr-launcher` to `nfsu.armhf` on launch and restores `archr-launcher` cleanly on exit.
  - Falls back cleanly to `KMSDRM` + `alsa` when launched outside Wayland (e.g., dArkOS / ArkOS).
- **Automatic R36S ArchR Nintendo-layout button remapping:**
  - Detects ArchR's `r36s_Gamepad` Nintendo button mapping (`a:b1,b:b0`) and automatically enables `NFSU_SWAP_AB=1` / `NFSU_SWAP_XY=1` so controls match physical face button positions (Bottom = Accelerate/Select, Right = Nitrous/Back, Left = Brake/Reverse, Top = Camera).
- **Automatic performance boost & clean restore:**
  - Temporarily raises CPU (`1416 MHz`) and devfreq GPU/DMC governors to `performance` while playing and restores previous governors and limits automatically on exit.

---

## Requirements

- **Handheld:** RK3326 / ARM Linux handheld with PortMaster, `armhf` 32-bit runtime libraries, SDL2, and OpenGL ES 3.x (tested on **R36S** with **ArchR / ArcherOS**, compatible with dArkOS, ROCKNIX, and Knulli).
- **Game files:** Your own installed **PC v1.4** copy of *Need for Speed: Underground* (with a no-DVD US or European `Speed.exe`, ~1.2 GB). Version 1.0 will not work — patch to 1.4 first.

---

## Installation

### Option 1 — Download from Releases (recommended)

1. Download `Need-for-Speed-Underground-PortMaster-v1.0.1-R36S-ArchR.zip` from [GitHub Releases](https://github.com/ruslan-k/nfs-underground-portmaster/releases/latest).
2. Extract the archive into your handheld's `ports/` folder (e.g., `/storage/games-external/ports/` or `/roms/ports/` on ArchR/dArkOS) so you have:
   ```text
   ports/
   ├── Need for Speed Underground.sh
   ├── Need for Speed Underground.png
   └── nfsug1/
       ├── nfsu.armhf
       ├── nfsu.cfg
       ├── port.json
       ├── README.md
       ├── licenses/LICENSE.nfsu.txt
       └── gamedata/          <-- copy your PC v1.4 game files here
   ```
3. Copy the entire contents of your installed **PC v1.4** *Need for Speed: Underground* folder (the folder containing `Speed.exe`, `Cars/`, `Tracks/`, `FrontEnd/`, `Movies/`, `Sound/`, etc.) into `ports/nfsug1/gamedata/`.
4. Launch **Need for Speed Underground** from your handheld's Ports menu.

### Option 2 — Clone repository

```bash
git clone https://github.com/ruslan-k/nfs-underground-portmaster.git
cd nfs-underground-portmaster
cp -r portmaster/* /path/to/sd/ports/
```

Then copy your PC v1.4 game files into `ports/nfsug1/gamedata/`.

---

## Controls

Face buttons are mapped by physical position regardless of printed letters:

| Button | Driving | Menus |
| :--- | :--- | :--- |
| Left stick / D-pad Left & Right | Steer | Move |
| Bottom button | Accelerate | Select |
| Left button | Brake / Reverse | — |
| Right button | Nitrous | Back |
| Top button | Change camera | Extra option |
| R1 / L1 | Handbrake / Look back | — |
| R2 / L2 / D-pad Up & Down / Right stick | Shift up / down | Move / rotate car |
| Select | Reset car to track | — |
| Start | Pause | Start / skip movie |
| **Select + L1** | Toggle on-screen FPS counter | Toggle FPS counter |
| **Select + Start** (hold 1s) | Quit to launcher | Quit to launcher |

---

## Configuration (`ports/nfsug1/nfsu.cfg`)

The included `nfsu.cfg` is pre-tuned for R36S (640×480, locked 30 FPS). Key options you can adjust:

- `frame_rate=30` (`30`, `60`, `90`, `120`, or `0` with `gles_pace_us=0` & `gles_swap_interval=0` for unthrottled)
- `graphics_preset=r36s` (`low`, `medium`, `high`, `max`, `r36s`)
- `car_reflection_interval=2` (draws 6 cube-map faces across 2 frames to save GPU time)
- `render_scale=100` (lower to `75` or `50` for extra headroom)
- `skip_intro=on` (skips intro videos)
- `show_fps=on` (uncomment to show FPS counter from startup; `Select + L1` toggles it live)
- `dpad_and_stick=on` (both D-pad and left stick active simultaneously)

For the full list of engine options and compile instructions, see [`portmaster/nfsug1/README.md`](portmaster/nfsug1/README.md).

---

## Packaging a Release Zip

```bash
./package.sh v1.0.1
```

`package.sh` refuses to run if `portmaster/nfsug1/gamedata/` contains any files other than `.gitkeep` and automatically strips logs, lock files, and driver shader caches (`gles_programs.bin`).

---

## Credits & License

- **Original Game:** Electronic Arts / EA Black Box (*Need for Speed: Underground*, 2003). No copyrighted game assets or binaries from EA are distributed here.
- **Static Recompilation (`NFSUG1VITA`):** [NDRWhun](https://github.com/NDRWhun) (MIT License).
- **PortMaster `armhf` Port (`nfsu1-recompiled-r36s`):** [manuelpllull](https://github.com/manuelpllull/nfsu1-recompiled-r36s).
- **ArchR / R36S Launch Script, Sway/PipeWire Integration & Config Tuning:** [ruslan-k](https://github.com/ruslan-k).
