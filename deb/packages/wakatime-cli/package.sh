# shellcheck shell=bash

UPSTREAM=wakatime/wakatime-cli
ARCHS=(amd64 arm64)
BRANCHES=("*")
RELEASE=1

TEST_CMD='HOME=/tmp wakatime-cli --version | grep -qE "^v?[0-9]+\.[0-9]+"
test -L /usr/bin/wakatime
HOME=/tmp wakatime --version | grep -qE "^v?[0-9]+\.[0-9]+"
dpkg -L wakatime-cli | grep -q /usr/share/doc/wakatime-cli/copyright'

prepare() {
  local version=$1 arch=$2
  local file="wakatime-cli-linux-${arch}.zip"

  download "https://github.com/$UPSTREAM/releases/download/v${version}/$file" "dl/$file"
  verify_sha256 "dl/$file" "$(gh_asset_sha256 "$UPSTREAM" "v${version}" "$file")"

  mkdir -p unpack out
  bsdtar -xf "dl/$file" -C unpack

  install -Dm0755 "unpack/wakatime-cli-linux-${arch}" out/wakatime-cli
  check_glibc out/wakatime-cli

  cat > out/copyright <<'EOF'
Format: https://www.debian.org/doc/packaging-manuals/copyright-format/1.0/
Upstream-Name: wakatime-cli
Source: https://github.com/wakatime/wakatime-cli

Files: *
Copyright: WakaTime
License: BSD-3-Clause
 Licensed under the BSD 3-Clause License.
 See /usr/share/common-licenses/BSD and https://github.com/wakatime/wakatime-cli/blob/develop/LICENSE
EOF
}
