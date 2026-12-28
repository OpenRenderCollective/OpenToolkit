#!/bin/bash
# The Windows editor under Proton (scripts/cross_windows.py puts this checkout in it).
#   run_windows.sh [--project=/path/to/project.usda] [editor arguments...]
# OPENTOOLKIT_WINDOWS  the unpacked package (default: OpenToolkit-windows beside this checkout)
# REMIX_PLUS           a Remix Plus d3d9.dll of your own (default: the package's release build)
# OPENREMIX            an OpenRemix remix.dll of your own (likewise)
# PROTON               the proton script (default: Steam's Proton 11.0)
set -e
root="$(cd "$(dirname "$0")/.." && pwd)"
package="$(cd "${OPENTOOLKIT_WINDOWS:-$root/../OpenToolkit-windows}" && pwd)"
steam="$HOME/.local/share/Steam"
PROTON="${PROTON:-$steam/steamapps/common/Proton 11.0/proton}"
[ -x "$PROTON" ] || { echo "No Proton at $PROTON: install Proton 11.0 in Steam, or set PROTON" >&2; exit 1; }
windows() { printf 'Z:%s' "$(realpath "$1" | tr / '\\')"; }
arguments=()
for a in "$@"; do
  case "$a" in
    --project=/*) a="--project=$(windows "${a#--project=}")" ;;
  esac
  arguments+=("$a")
done
mkdir -p "$package/data/proton" "$package/data/settings"
export STEAM_COMPAT_DATA_PATH="$package/data/proton" STEAM_COMPAT_CLIENT_INSTALL_PATH="$steam" PROTON_ENABLE_NVAPI=1
export REMIX_STUDIO_SETTINGS_DIR="$(windows "$package/data/settings")"
export REMIX_RUNTIME_PATH="$(windows "${REMIX_PLUS:-$package/runtime/remix-plus/d3d9.dll}")"
export OPENREMIX_RUNTIME_PATH="$(windows "${OPENREMIX:-$package/runtime/openremix/remix.dll}")"
engine=OpenToolkit.exe
[ "${1:-}" = --headless ] && engine=OpenToolkit.console.exe
cd "$package"
# (In full: Proton starts nothing, and says nothing, for a path from here.)
exec "$PROTON" run "$package/bin/$engine" --path "$(windows "$package/app")" "${arguments[@]}"
