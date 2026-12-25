# shellcheck shell=bash
# Ported from AUR storcli PKGBUILD (includes current SAS3.5 phase + legacy P28 for SAS 9305 controllers).

ARCHS=(amd64 arm64)
BRANCHES=(007)
RELEASE=1

STORCLI_PINNED_VERSION="007.3811.0000"
STORCLI_PHASE="39"
STORCLI_SHA256="8487c1d099b451b2045e0d615cb081cba354891ee663cb30b621f2f51c94a40d"

STORCLI_LEGACY_VERSION="007.2703.0000.0000"
STORCLI_LEGACY_PHASE="28"
STORCLI_LEGACY_SHA256="c15ef2d5b66f1d5988aa2bc318c49025f248d69058533e02a8f0acc86681cc85"

TEST_CMD='storcli -v | grep -q "Ver 007\.3811\.0000"
storcli-legacy -v | grep -q "Ver 007\.2703\.0000\.0000"
/opt/MegaRAID/storcli/storcli -v | grep -q "Ver 007\.3811\.0000"
/opt/MegaRAID/storcli/storcli64 -v | grep -q "Ver 007\.3811\.0000"
/opt/MegaRAID/storcli/storcli-legacy -v | grep -q "Ver 007\.2703\.0000\.0000"
dpkg -L storcli | grep -q /usr/share/doc/storcli/ThirdPartyLicenseNotice.pdf
dpkg -L storcli | grep -q /usr/share/doc/storcli/copyright'

versions() {
  echo "$STORCLI_PINNED_VERSION"
  # Best-effort check against AUR RPC to surface a warning when Broadcom ships a new phase.
  local aur_ver
  aur_ver=$(curl -fsSL --max-time 10 "https://aur.archlinux.org/rpc/v5/info/storcli" 2>/dev/null |
    jq -r '.results[0].Version // empty' 2>/dev/null | cut -d- -f1 || true)
  if [[ -n $aur_ver && $aur_ver != "$STORCLI_PINNED_VERSION" ]]; then
    warn "storcli: AUR has $aur_ver (pinned $STORCLI_PINNED_VERSION); update STORCLI_PHASE and STORCLI_SHA256 in deb/packages/storcli/package.sh"
  fi
}

prepare() {
  local version=$1 arch=$2
  [[ $version == "$STORCLI_PINNED_VERSION" ]] ||
    die "storcli $version is not pinned in package.sh (pinned: $STORCLI_PINNED_VERSION)"

  command -v bsdtar >/dev/null 2>&1 || die "bsdtar (libarchive-tools) is required to unpack storcli archives"

  local base_url="https://docs.broadcom.com/docs-and-downloads/host-bus-adapters/host-bus-adapters-common-files"
  local cur_zip="STORCLI_SAS3.5_P${STORCLI_PHASE}.zip"
  local leg_zip="STORCLI_SAS3.5_P${STORCLI_LEGACY_PHASE}.zip"

  download "$base_url/sas_sata_nvme_12g_p${STORCLI_PHASE}/$cur_zip" "dl/$cur_zip"
  verify_sha256 "dl/$cur_zip" "$STORCLI_SHA256"

  download "$base_url/sas_sata_nvme_12g_p${STORCLI_LEGACY_PHASE}/$leg_zip" "dl/$leg_zip"
  verify_sha256 "dl/$leg_zip" "$STORCLI_LEGACY_SHA256"

  local arch_dir rpm_arch
  case $arch in
    amd64)
      arch_dir="Linux"
      rpm_arch="noarch"
      ;;
    arm64)
      arch_dir="ARM/Linux"
      rpm_arch="aarch64"
      ;;
    *)
      die "unsupported architecture $arch"
      ;;
  esac

  local cur_prefix="STORCLI_SAS3.5_P${STORCLI_PHASE}/univ_viva_cli_rel/Unified_storcli_all_os"
  local leg_prefix="STORCLI_SAS3.5_P${STORCLI_LEGACY_PHASE}/univ_viva_cli_rel/Unified_storcli_all_os"
  local cur_rpm="$cur_prefix/$arch_dir/storcli-${version}-1.${rpm_arch}.rpm"
  local leg_rpm="$leg_prefix/$arch_dir/storcli-${STORCLI_LEGACY_VERSION}-1.${rpm_arch}.rpm"
  local license_pdf="$cur_prefix/ThirdPartyLicenseNotice.pdf"

  bsdtar -xf "dl/$cur_zip" "$cur_rpm" "$license_pdf"
  bsdtar -xf "dl/$leg_zip" "$leg_rpm"

  mkdir -p unpack_cur unpack_leg out
  bsdtar -xf "$cur_rpm" -C unpack_cur
  bsdtar -xf "$leg_rpm" -C unpack_leg

  install -Dm0755 unpack_cur/opt/MegaRAID/storcli/storcli64 out/storcli
  install -Dm0755 unpack_leg/opt/MegaRAID/storcli/storcli64 out/storcli-legacy
  install -Dm0644 "$license_pdf" out/ThirdPartyLicenseNotice.pdf

  check_glibc out/storcli out/storcli-legacy

  cat > out/copyright <<EOF
Format: https://www.debian.org/doc/packaging-manuals/copyright-format/1.0/
Upstream-Name: storcli
Source: https://www.broadcom.com/

Files: *
Copyright: Broadcom Inc. All Rights Reserved.
License: Broadcom-Proprietary
 Proprietary Broadcom MegaRAID / HBA Storage Command Line Tool (StorCLI).
 Third-party open-source attributions are provided in:
 /usr/share/doc/storcli/ThirdPartyLicenseNotice.pdf
EOF
}
