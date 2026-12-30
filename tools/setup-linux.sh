#!/bin/bash
# Installs what BloodNote needs to build on Arch or Omarchy. Asks for your password (sudo).
#   - clang 22 and lld, from pacman. Clang 23.1.0 to 23.1.6 can build some loops wrongly, so not `clang`
#   - wgpu-native 29.0.1.1, into /usr/local (Blood only accepts it from a system folder)
set -euo pipefail
if [ "$(uname -m)" != "x86_64" ]; then
  echo "BloodNote Linux builds currently require x86_64." >&2
  exit 1
fi
sudo pacman -S --needed clang22 lld
command -v curl > /dev/null || { echo "curl is required." >&2; exit 1; }
command -v bsdtar > /dev/null || { echo "bsdtar (libarchive) is required." >&2; exit 1; }
url=https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.1.1/wgpu-linux-x86_64-release.zip
sum=95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
curl -fsSL -o "$tmp/wgpu.zip" "$url"
echo "$sum  $tmp/wgpu.zip" | sha256sum -c -
bsdtar -xf "$tmp/wgpu.zip" -C "$tmp"
sudo install -Dm644 -t /usr/local/include/webgpu "$tmp"/include/webgpu/*.h
sudo install -Dm755 -t /usr/local/lib "$tmp"/lib/libwgpu_native.so
echo "Done."
