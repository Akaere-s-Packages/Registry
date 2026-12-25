# shellcheck shell=bash

UPSTREAM=natesales/q
ARCHS=(amd64 arm64)
BRANCHES=("*")
RELEASE=1

TEST_CMD='q --version | grep -q "natesales/q version "
dpkg -L q-dns | grep -q /usr/share/doc/q-dns/copyright
dpkg -L q-dns | grep -q /usr/share/doc/q-dns/README.md'

prepare() {
  local version=$1 arch=$2
  local file="q_${version}_linux_${arch}.tar.gz"

  download "https://github.com/$UPSTREAM/releases/download/v${version}/$file" "dl/$file"
  verify_sha256 "dl/$file" "$(gh_asset_sha256 "$UPSTREAM" "v${version}" "$file")"

  mkdir -p unpack out
  tar -xzf "dl/$file" -C unpack

  install -Dm0755 unpack/q out/q
  install -Dm0644 unpack/LICENSE out/copyright
  install -Dm0644 unpack/README.md out/README.md

  check_glibc out/q
}
