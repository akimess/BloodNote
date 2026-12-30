#!/bin/bash
# Installs BloodNote for you alone, with an entry in the app menu. Asks for no password.
#
#   tools/install-linux.sh            build and install, or update
#   tools/install-linux.sh remove     take it away again; notes and settings stay
#
# Run tools/setup-linux.sh once before this. In the Linux download, this script is install.sh. There it
# installs the ready-made app beside it, and needs nothing else.
set -euo pipefail
cd "$(dirname "$0")"
if [ -f bloodnote ]; then
  ready=yes built=bloodnote fonts=fonts picture=bloodnote.svg
else
  cd ..
  ready=no built=build/bloodnote fonts=assets/fonts picture=assets/icon/bloodnote.svg
fi

data=${XDG_DATA_HOME:-$HOME/.local/share}
app=$HOME/.local/lib/bloodnote
command=${XDG_BIN_HOME:-$HOME/.local/bin}/bloodnote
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
  *) echo "Usage: $0 [remove]" >&2; exit 2 ;;
esac

if [ "$ready" = no ]; then
  # The Blood installer puts it here, so prepend it ahead of older copies on PATH.
  export PATH="$HOME/.blood/bin:$PATH"
  command -v blood > /dev/null || { echo "Blood 0.0.27 is missing. README.md says where to get it." >&2; exit 1; }
  # Not the usual clang: 23.1.0 to 23.1.6 can build some loops wrongly.
  export BLOOD_CC=${BLOOD_CC:-/usr/lib/llvm22/bin/clang}
  if ! command -v "$BLOOD_CC" > /dev/null || ! command -v ld.lld > /dev/null || [ ! -f /usr/local/lib/libwgpu_native.so ]; then
    echo "Something to build with is missing. Run tools/setup-linux.sh first." >&2
    exit 1
  fi

  # Gets the packages that are missing. Once they are here, this is quick.
  blood pkg fetch
  blood build -o build/bloodnote
fi

shopt -s nullglob
rm -rf -- "$app/lib" "$app/fonts"
if [ "$ready" = yes ]; then
  libs=(lib/*)
  if [ ${#libs[@]} -gt 0 ]; then install -Dm755 -t "$app/lib" "${libs[@]}"; fi
fi
install -Dm755 "$built" "$app/bloodnote"
font_files=("$fonts"/*)
if [ ${#font_files[@]} -gt 0 ]; then install -Dm644 -t "$app/fonts" "${font_files[@]}"; fi
mkdir -p "$(dirname "$command")"
ln -sfn "$app/bloodnote" "$command"
install -Dm644 "$picture" "$icon"
mkdir -p "$(dirname "$entry")"
# Escape special characters for Desktop Entry Exec quoting.
exec_path=$app/bloodnote
exec_path=${exec_path//\\/\\\\}
exec_path=${exec_path//\"/\\\"}
exec_path=${exec_path//\$/\\\$}
exec_path=${exec_path//\`/\\\`}
exec_path=${exec_path//%/%%}
cat > "$entry" <<END
[Desktop Entry]
Type=Application
Name=BloodNote
GenericName=Notes
Comment=Write notes in plain Markdown
Exec="$exec_path"
Icon=bloodnote
Terminal=false
Categories=Utility;TextEditor;
Keywords=markdown;writing;text;
StartupWMClass=bloodnote
END
refresh
echo "BloodNote is in your app menu."
