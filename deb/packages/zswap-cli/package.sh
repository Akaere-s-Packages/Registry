# shellcheck shell=bash

UPSTREAM=xvitaly/zswap-cli
ARCHS=(amd64 arm64)
BRANCHES=("*")
RELEASE=1

TEST_CMD='zswap-cli --version | grep -qE "zswap-cli.*[0-9]+\.[0-9]+"
zswap-cli --help | grep -q -- "--stats"
! ldd /usr/bin/zswap-cli | grep -q "not found"
test -f /usr/share/zswap-cli/system.conf
test -d /etc/zswap-cli
test -f /usr/lib/systemd/system/zswap-cli.service
test -f /usr/share/bash-completion/completions/zswap-cli
test -f /usr/share/metainfo/org.easycoding.zswap-cli.metainfo.xml
test -f /usr/share/man/man1/zswap-cli.1.gz
dpkg -L zswap-cli | grep -q /usr/share/doc/zswap-cli/copyright
dpkg -L zswap-cli | grep -q /usr/share/doc/zswap-cli/README.md'

prepare() {
  local version=$1 arch=$2
  local file="zswap-cli-${version}.tar.gz"

  download "https://github.com/$UPSTREAM/archive/refs/tags/v${version}.tar.gz" "dl/$file"

  local expected_sha got_sha
  expected_sha=$(gh_api "repos/$UPSTREAM/commits/v${version}" | jq -r '.sha // empty')
  [[ $expected_sha =~ ^[0-9a-f]{40}$ ]] || die "could not resolve git commit SHA for $UPSTREAM v${version}"
  got_sha=$(git get-tar-commit-id < <(gzip -dc "dl/$file"))
  [[ $got_sha == "$expected_sha" ]] || die "commit SHA mismatch for $file (expected $expected_sha, got ${got_sha:-empty})"

  mkdir -p src out
  tar -xzf "dl/$file" -C src --strip-components=1

  local jobs
  jobs=$(( $(nproc) / 2 ))
  (( jobs >= 1 )) || jobs=1

  local engine net_args=()
  engine=$(container_engine)
  [[ -z $(container_net_args) ]] || net_args+=("$(container_net_args)")

  "$engine" run --rm --platform "linux/$arch" "${net_args[@]}" \
    -v "$PWD:/work" \
    -w /work \
    -e JOBS="$jobs" \
    docker.io/library/debian:stable bash -euxc '
      export DEBIAN_FRONTEND=noninteractive
      apt-get update -qq
      apt-get install -y -qq --no-install-recommends \
        build-essential \
        cmake \
        pkgconf \
        linux-libc-dev \
        libboost-program-options-dev \
        systemd-dev \
        pandoc

      eval "$(dpkg-buildflags --export=sh)"
      export CXXFLAGS="${CXXFLAGS} ${CPPFLAGS}"

      cmake -S /work/src -B /tmp/build \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX:PATH=/usr \
        -DCMAKE_INSTALL_SYSCONFDIR:PATH=/etc \
        -DBUILD_DOC:BOOL=OFF \
        -DBUILD_MANPAGE:BOOL=ON \
        -DBUILD_METAINFO:BOOL=ON \
        -DBUILD_SHELL_COMPLETION:BOOL=ON \
        -DBUILD_TESTS:BOOL=OFF \
        -DINCLUDE_COMMIT_HASH:BOOL=OFF \
        -DINSTALL_CONFIG_FILE:BOOL=ON \
        -DLINK_ALL_STATICALLY:BOOL=OFF \
        -DLINK_BOOST_STATICALLY:BOOL=ON \
        -DLINK_ENABLE_OPTIMIZATIONS:BOOL=ON \
        -DSYSTEMD_INTEGRATION:BOOL=ON
      cmake --build /tmp/build --parallel "$JOBS"
      DESTDIR=/tmp/pkg cmake --install /tmp/build

      strip --strip-unneeded /tmp/pkg/usr/bin/zswap-cli
      gzip -9nf /tmp/pkg/usr/share/man/man1/zswap-cli.1

      unit_src=$(find /tmp/pkg -name zswap-cli.service -print -quit)
      test -n "$unit_src"

      install -Dm0755 /tmp/pkg/usr/bin/zswap-cli /work/out/zswap-cli
      install -Dm0644 /tmp/pkg/usr/share/zswap-cli/system.conf /work/out/system.conf
      install -Dm0644 "$unit_src" /work/out/zswap-cli.service
      install -Dm0644 /tmp/pkg/usr/share/bash-completion/completions/zswap-cli /work/out/zswap-cli.bash-completion
      install -Dm0644 /tmp/pkg/usr/share/metainfo/org.easycoding.zswap-cli.metainfo.xml /work/out/org.easycoding.zswap-cli.metainfo.xml
      install -Dm0644 /tmp/pkg/usr/share/man/man1/zswap-cli.1.gz /work/out/zswap-cli.1.gz
      chown -R "$(stat -c "%u:%g" /work)" /work/out
    '

  install -Dm0644 src/LICENSE out/copyright
  install -Dm0644 src/README.md out/README.md

  check_glibc out/zswap-cli
}
