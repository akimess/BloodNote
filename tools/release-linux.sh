#!/bin/bash
# Makes the Linux download for a release: build/BloodNote-VERSION-linux-x64.tar.gz
#
#   tools/release-linux.sh 0.1.0
#
# Run tools/setup-linux.sh once before this. The same code and tools give the same file.
set -euo pipefail
cd "$(dirname "$0")/.."

version=${1:?Usage: tools/release-linux.sh VERSION}
name=BloodNote-$version-linux-x64
wgpu=/usr/local/lib/libwgpu_native.so
export PATH="$PATH:$HOME/.blood/bin"
blood=$HOME/.blood/toolchains/v0.0.22

# Only the official wgpu-native 29.0.1.1, which setup-linux.sh installs, goes into a download.
echo "be0d8270dd9d78e1039eeb413ee21be8a89776a752e56d6b0f57eefbbc2d749c  $wgpu" | sha256sum -c --quiet -

tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
out=$tmp/BloodNote
mkdir -p "$out" build

# Other people don't have wgpu in /usr/local, so this app looks in the lib folder beside it instead.
cat > "$tmp/cc" <<'END'
#!/bin/bash
args=()
for a in "$@"; do
  [ "$a" = "-Wl,-rpath,/usr/local/lib" ] && a='-Wl,-rpath,$ORIGIN/lib'
  args+=("$a")
done
exec "$BLOODNOTE_CC" "${args[@]}"
END
chmod +x "$tmp/cc"
blood pkg fetch
BLOODNOTE_CC="$PWD/tools/cc" BLOOD_CC="$tmp/cc" blood build -o "$out/bloodnote"
if ! readelf -d "$out/bloodnote" | grep -qF 'runpath: [$ORIGIN/lib]'; then
  echo "The app doesn't look for wgpu beside itself, so it would only start on this computer." >&2
  exit 1
fi

install -Dm755 -t "$out/lib" "$wgpu"
install -Dm644 -t "$out/fonts" assets/fonts/*
install -Dm644 assets/icon/bloodnote.svg "$out/bloodnote.svg"
install -Dm755 tools/install-linux.sh "$out/install.sh"
sed "s/VERSION/$version/" assets/linux/README.txt > "$out/README.txt"
install -Dm644 LICENSE "$out/licences/BloodNote.txt"
install -Dm644 "$blood/LICENSE" "$out/licences/Blood.txt"
install -Dm644 "$blood/THIRD-PARTY-NOTICES.md" "$out/licences/Blood-third-party-notices.md"
install -Dm644 "$blood/UNICODE-LICENSE.txt" "$out/licences/Unicode.txt"
install -Dm644 assets/linux/wgpu-native.txt "$out/licences/wgpu-native.txt"
chmod 755 "$out" "$out/bloodnote"
chmod 644 "$out/README.txt"

# No user name, group or build time, so nothing about this computer ends up in the file.
tar -C "$tmp" --sort=name --owner=0 --group=0 --numeric-owner --mtime="@$(git log -1 --format=%ct)" \
  -cf - BloodNote | gzip -9n > "build/$name.tar.gz"
cd build
sha256sum "$name.tar.gz"
