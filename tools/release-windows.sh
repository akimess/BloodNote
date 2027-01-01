#!/bin/bash
# Makes the two Windows downloads for a release, on Linux, from an app that was built on Windows:
# build/BloodNote-VERSION-windows-x64-setup.exe, the installer, and build/BloodNote-VERSION-windows-x64.zip
#
#   tools/release-windows.sh 0.1.5 FOLDER
#
# FOLDER holds BloodNote.exe and vcruntime140.dll, the way `tools\windows.ps1 build -NoConsole` makes them.
# The installer is made with NSIS. Without that on this computer, a Debian container does it, with Podman.
# The same files and tools give the same downloads.
set -euo pipefail

version=${1:?Usage: tools/release-windows.sh VERSION FOLDER}
built=$(realpath "${2:?Usage: tools/release-windows.sh VERSION FOLDER}")
cd "$(dirname "$0")/.."
if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Invalid version: $version" >&2
  exit 2
fi
name=BloodNote-$version-windows-x64
blood=${BLOOD_HOME:-$HOME/.blood}/toolchains/v0.0.30

if ! grep -qF "version: \"$version\"" package.blood; then
  echo "package.blood has another version. Change it to $version first: Windows shows it to people." >&2
  exit 1
fi
for file in BloodNote.exe vcruntime140.dll; do
  if [ ! -f "$built/$file" ]; then
    echo "There is no $file in $built." >&2
    exit 1
  fi
done
# The app is built somewhere else, so look whether it is the right one, and the runtime the licence text names.
python3 -I - "$version" "$built" assets/windows/Microsoft-runtime.txt <<'END'
import re, struct, sys
version, built, about = sys.argv[1:]
app = open(f"{built}/BloodNote.exe", "rb").read()
pe = struct.unpack_from("<I", app, 0x3C)[0]
if "ProductVersion\0".encode("utf-16-le") not in app or f"{version}\0".encode("utf-16-le") not in app:
    sys.exit(f"BloodNote.exe is not version {version}. Build it again.")
if struct.unpack_from("<H", app, pe + 24 + 68)[0] != 2:
    sys.exit("BloodNote.exe opens a console window. Build it with -NoConsole.")
runtime = re.search(r"version ([\d.]+\d)", open(about).read())[1]
if runtime.encode("utf-16-le") not in open(f"{built}/vcruntime140.dll", "rb").read():
    sys.exit(f"vcruntime140.dll is not version {runtime}, which {about} names.")
END

tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
out=$tmp/files
mkdir -p build
install -Dm644 -t "$out" "$built/BloodNote.exe" "$built/vcruntime140.dll"
install -Dm644 -t "$out/fonts" assets/fonts/*
install -Dm644 LICENSE "$out/licences/BloodNote.txt"
install -Dm644 "$blood/LICENSE" "$out/licences/Blood.txt"
install -Dm644 "$blood/THIRD-PARTY-NOTICES.md" "$out/licences/Blood-third-party-notices.md"
install -Dm644 "$blood/UNICODE-LICENSE.txt" "$out/licences/Unicode.txt"
install -Dm644 assets/windows/Microsoft-runtime.txt "$out/licences/Microsoft-runtime.txt"
# Notepad on older Windows needs these line endings.
sed -i 's/\r*$/\r/' "$out"/licences/*.txt
install -m644 -t "$tmp" tools/installer.nsi assets/icon/bloodnote.ico assets/windows/wizard.bmp
# The files' times go into the installer, so they are always the same: those of the last commit.
when=$(git log -1 --format=%ct)
find "$tmp" -exec touch -d "@$when" {} +
options=(-V2 -WX "-DVERSION=$version" "-DNUMBERS=$version.0" "-DKILOBYTES=$(du -sk --apparent-size "$out" | cut -f1)" installer.nsi)
if command -v makensis > /dev/null; then
  (cd "$tmp" && makensis "${options[@]}")
else
  podman build -q -t bloodnote-nsis - > /dev/null <<'END'
FROM docker.io/library/debian:13
RUN apt-get update -q && apt-get install -qy --no-install-recommends nsis
END
  podman run --rm --network none -v "$tmp:/work" -w /work bloodnote-nsis makensis "${options[@]}"
fi
mv "$tmp/BloodNote-setup.exe" "build/$name-setup.exe"
chmod 644 "build/$name-setup.exe"

# The zip has the same files, and a few words on what to do with them.
python3 -I - "$out" "$version" assets/windows/README.txt "build/$name.zip" "$when" <<'END'
import pathlib, sys, time, zipfile
out, version, readme, target, when = sys.argv[1:]
files = {str(p.relative_to(out)): p.read_bytes() for p in pathlib.Path(out).rglob("*") if p.is_file()}
files["README.txt"] = open(readme).read().replace("VERSION", version).replace("\n", "\r\n").encode()
with zipfile.ZipFile(target, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
    for name in sorted(files):
        entry = zipfile.ZipInfo(f"BloodNote/{name}", time.gmtime(int(when))[:6])
        entry.compress_type, entry.external_attr, entry.create_system = zipfile.ZIP_DEFLATED, 0o100644 << 16, 3
        z.writestr(entry, files[name])
END
cd build
sha256sum "$name-setup.exe" "$name.zip"
