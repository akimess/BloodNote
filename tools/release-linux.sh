#!/bin/bash
# Makes the Linux download for a release: build/BloodNote-VERSION-linux-x64.tar.gz
#
#   tools/release-linux.sh 0.1.5
#
# Run tools/setup-linux.sh once before this. The same code and tools give the same file.
set -euo pipefail
cd "$(dirname "$0")/.."

version=${1:?Usage: tools/release-linux.sh VERSION}
if [[ ! "$version" =~ ^[0-9A-Za-z._-]+$ ]]; then
  echo "Invalid version: $version" >&2
  exit 2
fi
name=BloodNote-$version-linux-x64
wgpu=/usr/local/lib/libwgpu_native.so
export PATH="$HOME/.blood/bin:$PATH"
blood=${BLOOD_HOME:-$HOME/.blood}/toolchains/v0.0.25

if ! grep -qF "version: \"$version\"" package.blood; then
  echo "package.blood has another version. Change it to $version first: Windows shows it to people." >&2
  exit 1
fi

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
exec clang "${args[@]}"
END
chmod +x "$tmp/cc"
blood pkg fetch
# Blood 0.0.25's ready-made library needs glibc 2.42 (anomalyco/blood#7041). Naming a processor makes Blood
# compile that code itself, which avoids it. BloodNote needs AVX2 either way, and haswell is the first with it.
BLOOD_CPU=haswell BLOOD_CC="$tmp/cc" blood build -o "$out/bloodnote"
if ! readelf -d "$out/bloodnote" | grep -qiE 'runpath:.*\[\$ORIGIN/lib\]'; then
  echo "The app doesn't look for wgpu beside itself, so it would only start on this computer." >&2
  exit 1
fi
# The README and the release notes promise glibc 2.38, so that it starts on Ubuntu 24.04.
glibc=$(objdump -T "$out/bloodnote" "$wgpu" | grep -oE 'GLIBC_[0-9.]+' | sort -uV | tail -1)
if [ "$(printf '%s\n' GLIBC_2.38 "$glibc" | sort -V | tail -1)" != GLIBC_2.38 ]; then
  echo "The app needs $glibc, so it wouldn't start on Ubuntu 24.04 or Debian 13." >&2
  exit 1
fi

install -Dm755 -t "$out/lib" "$wgpu"
install -Dm644 -t "$out/fonts" assets/fonts/*
install -Dm644 assets/icon/bloodnote.svg "$out/bloodnote.svg"
install -Dm755 tools/install-linux.sh "$out/install.sh"
sed "s|VERSION|$version|g" assets/linux/README.txt > "$out/README.txt"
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
