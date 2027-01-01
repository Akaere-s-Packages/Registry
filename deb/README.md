# DEB Package Recipes (`deb/`)

Declarative `.deb` packaging recipes (`amd64` / `arm64`) wrapping official upstream release binaries via [`nFPM`](https://nfpm.goreleaser.com/). All build, container-test, APT repository indexing/signing, R2 publishing, and `WebSite-Kit` synchronization scripts live in [`Akaere-s-Packages/workflow-build-kit`](https://github.com/Akaere-s-Packages/workflow-build-kit) under `backends/deb/` and `.github/workflows/deb-repo.yml`.

## Layout

```text
deb/
├── packages/
│   ├── ddns-go/               # Dynamic DNS updater with WebUI (amd64 + arm64)
│   ├── ecapture/              # eBPF TLS/system audit tracing utility (amd64 + arm64)
│   ├── oxidns/                # Programmable Rust DNS engine (amd64 + arm64, Debian 13+ glibc)
│   ├── q-dns/                 # CLI DNS client with DoT/DoH/DoQ/ODoH (amd64 + arm64)
│   ├── storcli/               # Broadcom MegaRAID StorCLI (amd64 + arm64, P39 + legacy P28)
│   ├── vento/                 # VNC/RDP/SPICE/RustDesk remote desktop client (amd64)
│   ├── vkpeak/                # Vulkan device peak compute & bandwidth profiler (amd64)
│   ├── wakatime-cli/          # WakaTime CLI for editor plugins (amd64 + arm64)
│   ├── y-cruncher/            # Multi-threaded Pi benchmark (amd64, dynamic oneTBB + NUMA)
│   └── zswap-cli/             # Linux zswap kernel module configuration CLI (amd64 + arm64)
└── versions.json              # Published VERSION-RELEASE state (managed automatically by CI)
```

## Adding a Package

Create `deb/packages/<name>/package.sh` and `deb/packages/<name>/nfpm.yaml`:

- **`package.sh`** defines:
  - `ARCHS=(amd64 arm64)` (default) or `ARCHS=(amd64)`
  - `BRANCHES=(...)` — tracked upstream release prefixes (e.g. `(0)`, `(2)`, `(007)`)
  - `RELEASE=1` — increment when shipping a packaging fix without an upstream version bump
  - `UPSTREAM=owner/repo` (for GitHub Releases autoupdate) or a custom `versions()` function
  - `TEST_CMD='...'` — verification commands executed inside a clean Debian stable container after `apt-get install`
  - `prepare() { ... }` (`prepare VERSION ARCH`) — downloads and verifies upstream archives (`verify_sha256`, `verify_sums`, or `gh_asset_sha256`), runs `check_glibc` on dynamically linked binaries, and stages files referenced by `nfpm.yaml`.
- **`nfpm.yaml`** sets `version_schema: none` so non-SemVer upstream version strings (such as `007.3811.0000` or 4-part versions like `0.8.7.9547`) are preserved verbatim.

## Local Build & Verification

With a local checkout of `workflow-build-kit` next to `Registry`:

```bash
export DEB_ROOT="$PWD/deb"
../workflow-build-kit/backends/deb/check.sh
../workflow-build-kit/backends/deb/build.sh storcli 007.3811.0000 amd64 arm64
../workflow-build-kit/backends/deb/test.sh storcli 007.3811.0000 amd64
```
