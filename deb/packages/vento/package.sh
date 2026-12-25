# shellcheck shell=bash

UPSTREAM=pgaskin/vento
ARCHS=(amd64)
BRANCHES=("*")
RELEASE=1

TEST_CMD='test -L /usr/bin/vento
vento --version | grep -q "^vento "
out=$(vento --list)
echo "$out" | grep -q "^libvnc /usr/lib/vento/lib/libvento_libvnc\.so"
echo "$out" | grep -q "^tigervnc /usr/lib/vento/lib/libvento_tigervnc\.so"
echo "$out" | grep -q "^freerdp /usr/lib/vento/lib/libvento_freerdp\.so"
! ldd /usr/lib/vento/vento /usr/lib/vento/lib/*.so | grep -q "not found"
dpkg -L vento | grep -q /usr/share/doc/vento/copyright'

versions() {
  gh_api "repos/$UPSTREAM/releases?per_page=30" |
    jq -r '.[] | select(.draft | not) | select(.prerelease | not) | select(any(.assets[]; .name == "vento-x86_64-linux-gnu.tar.gz")) | .tag_name | sub("^v"; "")'
}

prepare() {
  local version=$1 arch=$2
  [[ $arch == amd64 ]] || die "vento only supports amd64"

  local file="vento-x86_64-linux-gnu.tar.gz"
  download "https://github.com/$UPSTREAM/releases/download/v${version}/$file" "dl/$file"
  verify_sha256 "dl/$file" "$(gh_asset_sha256 "$UPSTREAM" "v${version}" "$file")"

  mkdir -p unpack out/lib
  chmod 0755 out/lib
  tar -xzf "dl/$file" -C unpack --strip-components=1

  install -Dm0755 unpack/vento out/vento
  local lib
  for lib in unpack/lib/*.so; do
    install -Dm0644 "$lib" "out/lib/$(basename "$lib")"
  done

  check_glibc out/vento out/lib/*.so

  cat > out/copyright <<'EOF'
Format: https://www.debian.org/doc/packaging-manuals/copyright-format/1.0/
Upstream-Name: vento
Source: https://github.com/pgaskin/vento

Files: *
Copyright: Patrick Gaskin
License: GPL-3.0-only
 Licensed under the GNU General Public License version 3.
 See /usr/share/common-licenses/GPL-3 and https://github.com/pgaskin/vento/blob/master/LICENSE
EOF
}
