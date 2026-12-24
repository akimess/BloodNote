#!/bin/bash
# Installs BloodNote for you alone, with an entry in the app menu. Asks for no password.
#
#   tools/install-linux.sh            build and install, or update
#   tools/install-linux.sh remove     take it away again; notes and settings stay
#
# Run tools/setup-linux.sh once before this.
set -euo pipefail
cd "$(dirname "$0")/.."

data=${XDG_DATA_HOME:-$HOME/.local/share}
app=$HOME/.local/lib/bloodnote
command=$HOME/.local/bin/bloodnote
entry=$data/applications/bloodnote.desktop
icon=$data/icons/hicolor/scalable/apps/bloodnote.svg

# Menus keep lists of apps and icons. Only lists that are already there need renewing.
refresh() {
  if [ -f "$data/applications/mimeinfo.cache" ] && command -v update-desktop-database > /dev/null; then
    update-desktop-database -q "$data/applications" || true
  fi
  if [ -f "$data/icons/hicolor/icon-theme.cache" ] && command -v gtk-update-icon-cache > /dev/null; then
    gtk-update-icon-cache -qtf "$data/icons/hicolor" || true
  fi
}

case ${1:-install} in
  install) ;;
  remove)
    rm -rf -- "$app"
    rm -f -- "$command" "$entry" "$icon"
    refresh
    echo "BloodNote is removed. Your notes and settings are still there."
    exit
    ;;
  *) echo "Usage: tools/install-linux.sh [remove]" >&2; exit 2 ;;
esac

# The Blood installer puts it here, but not on everyone's PATH.
export PATH="$PATH:$HOME/.blood/bin"
command -v blood > /dev/null || { echo "Blood 0.0.22 is missing. README.md says where to get it." >&2; exit 1; }
if ! command -v clang > /dev/null || ! command -v ld.lld > /dev/null || [ ! -f /usr/local/lib/libwgpu_native.so ]; then
  echo "Something to build with is missing. Run tools/setup-linux.sh first." >&2
  exit 1
fi

# Blood does not download missing packages by itself. Once they are here, this is quick.
blood pkg fetch
BLOOD_CC="$PWD/tools/cc" blood build -o build/bloodnote

install -Dm755 build/bloodnote "$app/bloodnote"
install -Dm644 -t "$app/fonts" assets/fonts/*
mkdir -p "$(dirname "$command")"
ln -sfn "$app/bloodnote" "$command"
install -Dm644 assets/icon/bloodnote.svg "$icon"
mkdir -p "$(dirname "$entry")"
cat > "$entry" <<END
[Desktop Entry]
Type=Application
Name=BloodNote
GenericName=Notes
Comment=Write notes in plain Markdown
Exec="$app/bloodnote"
Icon=bloodnote
Terminal=false
Categories=Utility;TextEditor;
Keywords=markdown;writing;text;
StartupWMClass=bloodnote
END
refresh
echo "BloodNote is in your app menu."
