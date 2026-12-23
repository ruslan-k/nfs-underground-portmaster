#!/bin/bash
# PortMaster launch script: Need for Speed: Underground (PC 1.4), statically recompiled (UG1-portmaster armhf).
# Tuned for R36S (RK3326, Mali-G31, 640x480) on ArchR (Sway/Wayland + libmali),
# while remaining compatible with dArkOS, ROCKNIX, and Knulli.
#
# Game files live in ports/nfsug1/gamedata/ (English PC 1.4 installation: Speed.exe, Cars, Tracks, etc.)

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
elif [ -d "/mnt/mmc/MUOS/PortMaster/" ]; then
  controlfolder="/mnt/mmc/MUOS/PortMaster"
elif [ -d "/mnt/sdcard/MUOS/PortMaster/" ]; then
  controlfolder="/mnt/sdcard/MUOS/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

export PORT_32BIT="Y"
if [ -f "$controlfolder/control.txt" ]; then
  source "$controlfolder/control.txt"
  [ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
  type get_controls >/dev/null 2>&1 && get_controls
fi

[ -z "${ESUDO:-}" ] && [ "$(id -u)" != "0" ] && command -v sudo >/dev/null 2>&1 && ESUDO=sudo
[ -z "${CUR_TTY:-}" ] && [ -w /dev/tty1 ] && CUR_TTY=/dev/tty1

SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
if [ -d "$SCRIPT_DIR/nfsug1" ]; then
  GAMEDIR="$SCRIPT_DIR/nfsug1"
elif [ -n "${directory:-}" ] && [ -d "/$directory/ports/nfsug1" ]; then
  GAMEDIR="/$directory/ports/nfsug1"
else
  GAMEDIR="$SCRIPT_DIR/nfsug1"
fi

cd "$GAMEDIR" || exit 1

if command -v flock >/dev/null 2>&1; then
  exec 9>"$GAMEDIR/.run.lock"
  flock -n 9 || exit 0
fi

[ -f log.txt ] && mv -f log.txt log.prev.txt
exec > >(tee "$GAMEDIR/log.txt") 2>&1
echo "Need for Speed: Underground (UG1-portmaster armhf), $(date)"
uname -a

export NFSU_DATA="$GAMEDIR/gamedata"
export NFSU_CONFIG="$GAMEDIR/nfsu.cfg"

if [ -z "$(find "$NFSU_DATA" -maxdepth 1 -type f -iname 'speed.exe' 2>/dev/null | head -1)" ]; then
  echo "ERROR: Speed.exe (PC 1.4) not found in $NFSU_DATA"
  type pm_message >/dev/null 2>&1 && pm_message "Copy Need for Speed Underground (PC 1.4) into ports/nfsug1/gamedata/"
  sleep 5
  type pm_finish >/dev/null 2>&1 && pm_finish
  exit 1
fi

# 32-bit ARM libraries & PipeWire/SPA plugins on 64-bit ArchR
export LD_LIBRARY_PATH="/usr/lib32:/usr/lib/arm-linux-gnueabihf${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
[ -d /usr/lib32/spa-0.2 ] && export SPA_PLUGIN_DIR="${SPA_PLUGIN_DIR:-/usr/lib32/spa-0.2}"
[ -d /usr/lib32/pipewire-0.3 ] && export PIPEWIRE_MODULE_DIR="${PIPEWIRE_MODULE_DIR:-/usr/lib32/pipewire-0.3/}"
export LIBGL_DRIVERS_PATH="${LIBGL_DRIVERS_PATH:-/usr/lib32/dri:/usr/lib/dri}"

has_wayland() {
  W_DIR="${XDG_RUNTIME_DIR:-/var/run/0-runtime-dir}"
  [ -d "$W_DIR" ] || W_DIR="/run/0-runtime-dir"
  W_SOCK="${WAYLAND_DISPLAY:-wayland-1}"
  [ -S "$W_DIR/$W_SOCK" ] || { W_SOCK=wayland-0; [ -S "$W_DIR/$W_SOCK" ]; } || return 1
  export XDG_RUNTIME_DIR="$W_DIR" WAYLAND_DISPLAY="$W_SOCK"
}

KMS_VT=0
if has_wayland; then
  export SDL_VIDEODRIVER="${SDL_VIDEODRIVER:-wayland}"
  export SWAYSOCK="${SWAYSOCK:-$XDG_RUNTIME_DIR/sway-ipc.0.sock}"
  export MALI_DEFAULT_DISPLAY="${MALI_DEFAULT_DISPLAY:-wayland}"
  export MALI_WAYLAND_AFBC="${MALI_WAYLAND_AFBC:-0}"
  export SDL_AUDIODRIVER="${SDL_AUDIODRIVER:-pulseaudio}"
  export PULSE_LATENCY_MSEC="${PULSE_LATENCY_MSEC:-60}"
else
  export SDL_VIDEODRIVER="${SDL_VIDEODRIVER:-KMSDRM}"
  KMS_VT=1
  export SDL_AUDIODRIVER="${SDL_AUDIODRIVER:-alsa}"
  export SDL_VIDEO_GL_DRIVER="${SDL_VIDEO_GL_DRIVER:-libGLESv2.so}"
  export SDL_VIDEO_EGL_DRIVER="${SDL_VIDEO_EGL_DRIVER:-libEGL.so}"
fi

echo "Video driver: ${SDL_VIDEODRIVER}, Audio driver: ${SDL_AUDIODRIVER}"

if [ -n "${sdl_controllerconfig:-}" ]; then
  export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
fi
if [ -z "${SDL_GAMECONTROLLERCONFIG_FILE:-}" ] && [ -f "$controlfolder/gamecontrollerdb.txt" ]; then
  export SDL_GAMECONTROLLERCONFIG_FILE="$controlfolder/gamecontrollerdb.txt"
fi

# R36S ArchR maps face buttons by Nintendo label (a:b1=right, b:b0=bottom, x:b2=top, y:b3=left).
# Swap AB and XY so UG1-portmaster reads physical positions: B(bottom)=Accelerate/Select, A(right)=Nitrous/Back,
# Y(left)=Brake/Reverse, X(top)=Camera/Extra.
MODEL="$(grep -m1 '^Hardware' /proc/cpuinfo 2>/dev/null; tr '\000' ' ' < /proc/device-tree/model 2>/dev/null; tr '\000' ' ' < /proc/device-tree/compatible 2>/dev/null)"
case "$MODEL" in
  *R36S*|*r36s*|*rk3326*|*RK3326*)
    if grep -q "r36s_Gamepad.*a:b1,b:b0" "${SDL_GAMECONTROLLERCONFIG_FILE:-/dev/null}" 2>/dev/null || \
       echo "${SDL_GAMECONTROLLERCONFIG:-}" | grep -q "r36s_Gamepad.*a:b1,b:b0"; then
      export NFSU_SWAP_AB="${NFSU_SWAP_AB:-1}"
      export NFSU_SWAP_XY="${NFSU_SWAP_XY:-1}"
    fi
    ;;
esac

wsys() { echo "$2" | ${ESUDO:-} tee "$1" >/dev/null 2>&1; }

# Boost GPU (650 MHz), DMC (666 MHz), and CPU (1416 MHz) while playing; restore cleanly on exit.
CLOCK_STATE=""
for dev in /sys/class/devfreq/*; do
  gov="$dev/governor"; [ -f "$gov" ] || continue
  if [ -f "$dev/max_freq" ] && [ -f "$dev/available_frequencies" ]; then
    top=$(tr ' ' '\n' < "$dev/available_frequencies" | sort -n | tail -1)
    oldmax=$(cat "$dev/max_freq" 2>/dev/null)
    if [ -n "$top" ] && [ -n "$oldmax" ] && [ "$top" -gt "$oldmax" ] 2>/dev/null; then
      wsys "$dev/max_freq" "$top" && CLOCK_STATE="$CLOCK_STATE $dev/max_freq=$oldmax"
    fi
  fi
  old=$(cat "$gov" 2>/dev/null)
  if grep -qw performance "$dev/available_governors" 2>/dev/null && wsys "$gov" performance; then
    CLOCK_STATE="$CLOCK_STATE $gov=$old"
  fi
done
for pol in /sys/devices/system/cpu/cpufreq/policy*; do
  [ -f "$pol/scaling_max_freq" ] || continue
  hw=$(cat "$pol/cpuinfo_max_freq")
  oldmax=$(cat "$pol/scaling_max_freq")
  oldgov=$(cat "$pol/scaling_governor")
  CLOCK_STATE="$CLOCK_STATE $pol/scaling_max_freq=$oldmax $pol/scaling_governor=$oldgov"
  wsys "$pol/scaling_max_freq" "$hw"
  wsys "$pol/scaling_governor" performance
done

FS_PID=""
cleanup() {
  [ -n "$FS_PID" ] && kill "$FS_PID" 2>/dev/null || true
  for entry in $CLOCK_STATE; do wsys "${entry%%=*}" "${entry#*=}"; done
  if [ -n "${WAYLAND_DISPLAY:-}" ] && command -v swaymsg >/dev/null 2>&1; then
    swaymsg '[app_id="archr-launcher"] focus, fullscreen enable' >/dev/null 2>&1 || true
  fi
  type pm_finish >/dev/null 2>&1 && pm_finish
  sync
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

chmod +x "$GAMEDIR/nfsu.armhf"
type pm_platform_helper >/dev/null 2>&1 && pm_platform_helper "$GAMEDIR/nfsu.armhf" >/dev/null 2>&1 || true

# Ensure fullscreen & focus on Sway even if launched outside PortMaster helper
if [ -n "${WAYLAND_DISPLAY:-}" ] && command -v swaymsg >/dev/null 2>&1; then
  (
    for _ in $(seq 1 60); do
      if swaymsg -t get_tree 2>/dev/null | grep -q '"app_id": "nfsu.armhf"'; then
        swaymsg '[app_id="archr-launcher"] fullscreen disable; [app_id="nfsu.armhf"] focus, fullscreen enable' >/dev/null 2>&1
        break
      fi
      sleep 0.25
    done
  ) &
  FS_PID=$!
fi

./nfsu.armhf
RC=$?
echo "exit code $RC"
exit $RC
