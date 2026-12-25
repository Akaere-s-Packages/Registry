# shellcheck shell=bash
# Ported from AUR y-cruncher PKGBUILD (uses upstream dynamic Linux build for oneTBB & NUMA support).

UPSTREAM=Mysticial/y-cruncher
ARCHS=(amd64)
BRANCHES=(0)
RELEASE=1
# Upstream dynamic Linux build is compiled against Ubuntu 24.04 (glibc 2.38, libstdc++ 13).
MAX_GLIBC=2.38
PKG_DEB_IMAGES="docker.io/library/debian:13 docker.io/library/ubuntu:24.04"

TEST_CMD='test -L /usr/bin/y-cruncher
test -f /etc/xdg/y-cruncher-username.conf
test -L /usr/lib/y-cruncher/Username.txt
mkdir -p /tmp/yc-test
y-cruncher colors:0 pause:-2 skip-warnings custom pi -dec:1000 -o /tmp/yc-test > /tmp/yc-test/out.log 2>&1 || { cat /tmp/yc-test/out.log; exit 1; }
grep -aq "Spot Check: Good" /tmp/yc-test/out.log || { cat /tmp/yc-test/out.log; exit 1; }
grep -q "^3\.14159265358979323846" "/tmp/yc-test/Pi - Dec - Chudnovsky.txt"
rm -rf /tmp/yc-test
dpkg -L y-cruncher | grep -q /usr/share/doc/y-cruncher/copyright
dpkg -L y-cruncher | grep -q /usr/share/doc/y-cruncher/USAGE'

versions() {
  # Filter releases that actually include the Linux dynamic tarball (skips Windows-only hotfixes like v0.8.7.9547b).
  gh_api "repos/$UPSTREAM/releases?per_page=30" |
    jq -r '.[] | select(.draft | not) | select(.prerelease | not) | select(any(.assets[]; .name | endswith("-dynamic.tar.xz"))) | .tag_name | sub("^v"; "")'
}

prepare() {
  local version=$1 arch=$2
  [[ $arch == amd64 ]] || die "y-cruncher only supports amd64"

  local file="y-cruncher.v${version}-dynamic.tar.xz"
  download "https://github.com/$UPSTREAM/releases/download/v${version}/$file" "dl/$file"
  verify_sha256 "dl/$file" "$(gh_asset_sha256 "$UPSTREAM" "v${version}" "$file")"

  mkdir -p pkg out
  tar -xJf "dl/$file" -C pkg --strip-components=1

  # Normalize upstream tarball permissions (strip group-write and bogus +x on text/shared-lib files).
  chmod -R u=rwX,go=rX pkg
  find pkg \( -name '*.txt' -o -name '*.cfg' -o -name '*.so*' \) -type f -exec chmod 0644 {} +

  # Move Username.txt into XDG config path (/etc/xdg/y-cruncher-username.conf) like AUR's PKGBUILD.
  sed '/Username: / s|Username.txt|/etc/xdg/y-cruncher-username.conf|' pkg/Username.txt > out/y-cruncher-username.conf
  rm -f pkg/Username.txt

  # Remove bundled libtbb.so.12 check? No: verify glibc requirement on launcher and all arch binaries.
  check_glibc pkg/y-cruncher
  local b
  for b in pkg/Binaries/*; do
    if [[ -f $b && -x $b ]]; then
      check_glibc "$b"
    fi
  done

  install -Dm0644 "pkg/Command Lines.txt" out/USAGE
  {
    cat "pkg/Read Me.txt"
    printf '\n\n================================================================================\nThird-Party Libraries\n================================================================================\n\n'
    cat "pkg/Binaries/Libraries.txt"
  } > out/copyright
}
