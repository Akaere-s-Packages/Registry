# shellcheck shell=bash

UPSTREAM=nihui/vkpeak
ARCHS=(amd64)
BRANCHES=("*")
RELEASE=1

TEST_CMD='test -x /usr/bin/vkpeak
! ldd /usr/bin/vkpeak | grep -q "not found"
out=$(vkpeak 0 copy-h2h 2>&1 || true)
echo "$out" | grep -qE "No vulkan device|copy-h2h[[:space:]]*="
dpkg -L vkpeak | grep -q /usr/share/doc/vkpeak/copyright
dpkg -L vkpeak | grep -q /usr/share/doc/vkpeak/README.md'

versions() {
  gh_api "repos/$UPSTREAM/releases?per_page=30" |
    jq -r '.[] | select(.draft | not) | select(.prerelease | not) | select(any(.assets[]; .name | endswith("-linux.zip"))) | .tag_name | sub("^v"; "")'
}

prepare() {
  local version=$1 arch=$2
  [[ $arch == amd64 ]] || die "vkpeak only supports amd64"

  local file="vkpeak-${version}-linux.zip"
  download "https://github.com/$UPSTREAM/releases/download/${version}/$file" "dl/$file"
  verify_sha256 "dl/$file" "$(gh_asset_sha256 "$UPSTREAM" "${version}" "$file")"

  mkdir -p unpack out
  bsdtar -xf "dl/$file" -C unpack --strip-components=1

  install -Dm0755 unpack/vkpeak out/vkpeak
  install -Dm0644 unpack/LICENSE out/copyright
  install -Dm0644 unpack/README.md out/README.md

  check_glibc out/vkpeak
}
