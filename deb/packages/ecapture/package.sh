# shellcheck shell=bash

UPSTREAM=gojue/ecapture
ARCHS=(amd64 arm64)
BRANCHES=("*")
RELEASE=1

TEST_CMD='ecapture --version | grep -q "eCapture version:"
ecapture --help | grep -q "ecapture"
dpkg -L ecapture | grep -q /usr/share/doc/ecapture/copyright
dpkg -L ecapture | grep -q /usr/share/doc/ecapture/README.md'

prepare() {
  local version=$1 arch=$2
  local file="ecapture-v${version}-linux-${arch}.tar.gz"

  download "https://github.com/$UPSTREAM/releases/download/v${version}/$file" "dl/$file"
  verify_sha256 "dl/$file" "$(gh_asset_sha256 "$UPSTREAM" "v${version}" "$file")"

  mkdir -p unpack out
  tar -xzf "dl/$file" -C unpack --strip-components=1

  install -Dm0755 unpack/ecapture out/ecapture
  install -Dm0644 unpack/LICENSE out/copyright
  install -Dm0644 unpack/README.md out/README.md
  install -Dm0644 unpack/README-zh_Hans.md out/README-zh_Hans.md

  check_glibc out/ecapture
}
