# shellcheck shell=bash

UPSTREAM=svenshi/oxidns
ARCHS=(amd64 arm64)
BRANCHES=("*")
RELEASE=1
# Upstream Debian releases link against glibc 2.39 (supported by Debian 13 trixie, glibc 2.41).
MAX_GLIBC=2.41
PKG_DEB_IMAGES="docker.io/library/debian:13"

TEST_CMD='oxidns --version | grep -q "^oxidns "
! ldd /usr/bin/oxidns | grep -q "not found"
oxidns check -c /etc/oxidns/config.yaml -d /var/lib/oxidns | grep -q "Configuration is valid"
test -f /etc/oxidns/config.yaml
test -f /usr/lib/systemd/system/oxidns.service
test -L /var/lib/oxidns/webui
test -f /var/lib/oxidns/webui/index.html
dpkg -L oxidns | grep -q /usr/share/doc/oxidns/copyright'

versions() {
  gh_api "repos/$UPSTREAM/releases?per_page=30" |
    jq -r '.[] | select(.draft | not) | select(.prerelease | not) | select(any(.assets[]; .name | endswith("_amd64.deb")) and any(.assets[]; .name | endswith("_arm64.deb"))) | .tag_name | sub("^v"; "")'
}

prepare() {
  local version=$1 arch=$2
  command -v bsdtar >/dev/null 2>&1 || die "bsdtar (libarchive-tools) is required to unpack oxidns deb"

  local file
  file=$(gh_api "repos/$UPSTREAM/releases/tags/v${version}" |
    jq -r --arg suffix "_${arch}.deb" '.assets[] | select(.name | endswith($suffix)) | .name' | head -n1)
  [[ -n $file ]] || die "no _${arch}.deb asset found in $UPSTREAM v${version}"

  download "https://github.com/$UPSTREAM/releases/download/v${version}/$file" "dl/$file"
  verify_sha256 "dl/$file" "$(gh_asset_sha256 "$UPSTREAM" "v${version}" "$file")"

  mkdir -p deb_ar unpack out
  bsdtar -xf "dl/$file" -C deb_ar 'data.tar*'
  local data_tar
  data_tar=$(find deb_ar -maxdepth 1 -name 'data.tar*' | head -n1)
  [[ -n $data_tar ]] || die "missing data.tar.* in $file"
  bsdtar -xf "$data_tar" -C unpack

  install -Dm0755 unpack/usr/bin/oxidns out/oxidns
  install -Dm0644 unpack/etc/oxidns/config.yaml out/config.yaml
  install -Dm0644 unpack/usr/share/doc/oxidns/copyright out/copyright
  cp -a unpack/usr/share/oxidns/webui out/webui
  chmod -R u=rwX,go=rX out/webui
  find out/webui -type f -exec chmod 0644 {} +

  check_glibc out/oxidns
}
