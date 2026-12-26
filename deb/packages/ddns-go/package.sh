# shellcheck shell=bash

UPSTREAM=jeessy2/ddns-go
ARCHS=(amd64 arm64)
BRANCHES=("*")
RELEASE=1

TEST_CMD='ddns-go -v | grep -qE "^v?[0-9]+\.[0-9]+"
test -f /usr/lib/systemd/system/ddns-go.service
dpkg -L ddns-go | grep -q /usr/share/doc/ddns-go/copyright
dpkg -L ddns-go | grep -q /usr/share/doc/ddns-go/README.md'

prepare() {
  local version=$1 arch=$2
  local asset_arch file
  case $arch in
    amd64) asset_arch=x86_64 ;;
    arm64) asset_arch=arm64 ;;
    *) die "unsupported architecture $arch" ;;
  esac
  file="ddns-go_${version}_linux_${asset_arch}.tar.gz"

  download "https://github.com/$UPSTREAM/releases/download/v${version}/$file" "dl/$file"
  verify_sha256 "dl/$file" "$(gh_asset_sha256 "$UPSTREAM" "v${version}" "$file")"

  mkdir -p unpack out
  tar -xzf "dl/$file" -C unpack

  install -Dm0755 unpack/ddns-go out/ddns-go
  install -Dm0644 unpack/LICENSE out/copyright
  install -Dm0644 unpack/README.md out/README.md
  install -Dm0644 unpack/README_EN.md out/README_EN.md

  check_glibc out/ddns-go
}
