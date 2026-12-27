# Registry

The package manifest for Akaere's Packages. Each `<distro>/<type>/<name>/<name>.toml` describes one package; the `distro` directory names the target distribution (currently only `archlinux/`, since that's all this project builds for — the layout leaves room for others later), and `type` names the package's source within it (currently only `aur/`).

To add or update a package, edit its toml and open a PR: the PR automatically gets a preview build with the file diff posted as a comment. Once merged to `main`, it's automatically built, signed, published to the package repository, and synced to the [website](https://packages.pysio.online). Packages with `autoupdate = true` are checked daily against their AUR upstream, and a bump PR is opened automatically when a new version is available.

To remove a package, run the **remove-package** workflow with its name (Actions → remove-package → Run workflow): it opens a PR deleting the manifest, and merging that PR is what actually drops the package from the published repository — the build pipeline repo-removes it from the pacman database and deletes its files from storage. It refuses if another package here still hard-depends on it; if those are going too, list every name at once, comma-separated.

## Nix binary cache

`nix/flake.nix` re-exports upstream flake packages (currently `omp` from `github:can1357/oh-my-pi`) and builds packages without an upstream flake from `nix/pkgs/<name>/package.nix` against the flake's own `nixpkgs` input (currently `kwi`, KDE's libghostty-based terminal, tracking [master](https://invent.kde.org/utilities/kwi) via the `kwi-src` input). Every day the **nix-cache** workflow updates `nix/flake.lock` to each upstream's latest commit, builds every `packages.x86_64-linux` attribute, pushes the results to the [`akaere` Cachix cache](https://app.cachix.org/cache/akaere), and commits the new lock — only after everything built and was pushed, so the committed lock is always fully cached. A day with no upstream change builds nothing. To add a flake, add an input and a `packages.x86_64-linux` attribute to `nix/flake.nix`; to package a source tree, add a `flake = false` input for it plus a `nix/pkgs/<name>/package.nix` wired up via `pkgs.callPackage`. The push builds it right away.

A store path only matches when the consumer evaluates the same lock, so follow this flake's inputs instead of tracking upstream directly:

```nix
{
  inputs = {
    akaere.url = "github:Akaere-s-Packages/Registry?dir=nix";
    omp.follows = "akaere/omp";
  };
}
```

and trust the cache (NixOS):

```nix
nix.settings = {
  extra-substituters = [ "https://akaere.cachix.org" ];
  extra-trusted-public-keys = [ "akaere.cachix.org-1:tGTjjFMhKZFaxBrRo/8dpWjjEjXttHhqBJcX4ix5NzQ=" ];
};
```

`nix flake update akaere` then pulls the latest cached revision. Requires the `CACHIX_AUTH_TOKEN` secret (a write token for `akaere`).

## DEB / APT repository

`deb/packages/<name>/{package.sh,nfpm.yaml}` repackages official upstream `amd64` and `arm64` release binaries into `.deb` packages via [`nFPM`](https://nfpm.goreleaser.com/), orchestrated by `workflow-build-kit`'s **deb-repo** workflow (`backends/deb/`). Every push or daily check builds changed/updated packages on native `amd64` and `arm64` runners, tests installation and removal inside clean Debian and Ubuntu containers, publishes a GPG-signed APT repository to `https://repo.lilithya.su/deb`, records `VERSION-RELEASE` in `deb/versions.json`, and syncs metadata to the [website](https://packages.pysio.online). See [`deb/README.md`](deb/README.md) for the recipe specification.

Quick setup on Debian 12+ and Ubuntu 22.04+:

```bash
curl -fsSL https://repo.lilithya.su/deb/repo.sh | sudo bash
```

Or configure DEB822 manually:

```bash
sudo curl -fsSL https://repo.lilithya.su/akaere.gpg -o /usr/share/keyrings/akaere.asc
sudo tee /etc/apt/sources.list.d/akaere.sources >/dev/null <<EOF
Types: deb
URIs: https://repo.lilithya.su/deb
Suites: stable
Components: main
Architectures: $(dpkg --print-architecture)
Signed-By: /usr/share/keyrings/akaere.asc
EOF
sudo apt update
```

## Packages

<!-- PACKAGE_TABLE:START -->
| Package | Distro | Source | Version | Autoupdate | Last Updated | Details |
|---|---|---|---|---|---|---|
| 1password | archlinux | aur | 8.12.50-20 | yes | 2026-12-16 | [details](https://packages.pysio.online/packages/archlinux/1password/) |
| antigravity-cli | archlinux | aur | 1.6.4_4620199824064512-1 | yes | 2026-12-24 | [details](https://packages.pysio.online/packages/archlinux/antigravity-cli/) |
| antigravity-ide | archlinux | aur | 2.10.0-1 | yes | 2026-12-24 | [details](https://packages.pysio.online/packages/archlinux/antigravity-ide/) |
| asusctl | archlinux | aur | 6.4.0-1 | yes | 2026-11-01 | [details](https://packages.pysio.online/packages/archlinux/asusctl/) |
| carapace-bin | archlinux | aur | 1.8.6-1 | yes | 2026-12-24 | [details](https://packages.pysio.online/packages/archlinux/carapace-bin/) |
| claude-code | archlinux | aur | 2.1.358-1 | yes | 2026-12-24 | [details](https://packages.pysio.online/packages/archlinux/claude-code/) |
| datagrip | archlinux | aur | 2026.3.2-1 | yes | 2026-12-18 | [details](https://packages.pysio.online/packages/archlinux/datagrip/) |
| ddns-go-bin | archlinux | aur | 6.18.5-1 | yes | 2026-12-26 | [details](https://packages.pysio.online/packages/archlinux/ddns-go-bin/) |
| ecapture-bin | archlinux | aur | 2.12.2-1 | yes | 2026-12-24 | [details](https://packages.pysio.online/packages/archlinux/ecapture-bin/) |
| github-copilot-cli | archlinux | aur | 1.0.129-1 | yes | 2026-12-18 | [details](https://packages.pysio.online/packages/archlinux/github-copilot-cli/) |
| google-chrome | archlinux | aur | 159.0.8154.112-1 | yes | 2026-12-18 | [details](https://packages.pysio.online/packages/archlinux/google-chrome/) |
| infisical | archlinux | aur | 0.46.4-1 | yes | 2026-12-24 | [details](https://packages.pysio.online/packages/archlinux/infisical/) |
| intel-mlc | archlinux | aur | 3.13-1 | yes | 2026-12-24 | [details](https://packages.pysio.online/packages/archlinux/intel-mlc/) |
| kimi-code | archlinux | aur | 2.6.2-1 | yes | 2026-12-24 | [details](https://packages.pysio.online/packages/archlinux/kimi-code/) |
| ladybird-bin | archlinux | aur | 2026.52.0-1 | yes | 2026-12-24 | [details](https://packages.pysio.online/packages/archlinux/ladybird-bin/) |
| linuxqq | archlinux | aur | 5:3.2.36_55723-1 | yes | 2026-12-18 | [details](https://packages.pysio.online/packages/archlinux/linuxqq/) |
| lolia-cli | archlinux | aur | 0.71.0-1 | yes | 2026-11-01 | [details](https://packages.pysio.online/packages/archlinux/lolia-cli/) |
| mbw | archlinux | aur | 2.0-1 | yes | 2026-12-24 | [details](https://packages.pysio.online/packages/archlinux/mbw/) |
| mstflint | archlinux | aur | 4.38.1.1-1 | yes | 2026-12-24 | [details](https://packages.pysio.online/packages/archlinux/mstflint/) |
| netbird-bin | archlinux | aur | 0.86.0-1 | yes | 2026-12-24 | [details](https://packages.pysio.online/packages/archlinux/netbird-bin/) |
| nexttrace-bin | archlinux | aur | 1.7.7-1 | yes | 2026-12-07 | [details](https://packages.pysio.online/packages/archlinux/nexttrace-bin/) |
| noto-fonts-sc | archlinux | aur | 2:20210430-2 | yes | 2026-11-01 | [details](https://packages.pysio.online/packages/archlinux/noto-fonts-sc/) |
| oh-my-pi-bin | archlinux | aur | 19.8.14-1 | yes | 2026-12-24 | [details](https://packages.pysio.online/packages/archlinux/oh-my-pi-bin/) |
| oopz | archlinux | aur | 1.0.0-1 | yes | 2026-11-01 | [details](https://packages.pysio.online/packages/archlinux/oopz/) |
| opencode-bin | archlinux | aur | 1.19.6-1 | yes | 2026-11-17 | [details](https://packages.pysio.online/packages/archlinux/opencode-bin/) |
| optiscaler-client-bin | archlinux | aur | 1.1.0-1 | yes | 2026-12-24 | [details](https://packages.pysio.online/packages/archlinux/optiscaler-client-bin/) |
| orcaslicer-mcp-bin | archlinux | aur | 2.5.4_mcp.24-1 | yes | 2026-12-24 | [details](https://packages.pysio.online/packages/archlinux/orcaslicer-mcp-bin/) |
| paru | archlinux | aur | 2.2.1-1 | yes | 2026-11-18 | [details](https://packages.pysio.online/packages/archlinux/paru/) |
| paseo-bin | archlinux | aur | 0.22.4-2 | yes | 2026-12-27 | [details](https://packages.pysio.online/packages/archlinux/paseo-bin/) |
| pi | archlinux | aur | 1.12.0-1 | yes | 2026-12-25 | [details](https://packages.pysio.online/packages/archlinux/pi/) |
| piper-tts | archlinux | aur | 1.9.2-1 | yes | 2026-12-24 | [details](https://packages.pysio.online/packages/archlinux/piper-tts/) |
| python-zxing-cpp | archlinux | aur | 3.2.2-1 | yes | 2026-12-11 | [details](https://packages.pysio.online/packages/archlinux/python-zxing-cpp/) |
| qtscrcpy | archlinux | aur | 4.2.1-1 | yes | 2026-12-24 | [details](https://packages.pysio.online/packages/archlinux/qtscrcpy/) |
| rayburst | archlinux | aur | 4.1.4-1 | yes | 2026-12-24 | [details](https://packages.pysio.online/packages/archlinux/rayburst/) |
| rea-agents | archlinux | aur | 7.1.0-1 | yes | 2026-12-24 | [details](https://packages.pysio.online/packages/archlinux/rea-agents/) |
| repoq | archlinux | aur | 0.2.1-1 | yes | 2026-11-01 | [details](https://packages.pysio.online/packages/archlinux/repoq/) |
| rog-control-center | archlinux | aur | 6.4.0-1 | yes | 2026-11-01 | [details](https://packages.pysio.online/packages/archlinux/rog-control-center/) |
| samsung-unified-driver | archlinux | aur | 1.00.39-11 | yes | 2026-11-01 | [details](https://packages.pysio.online/packages/archlinux/samsung-unified-driver/) |
| samsung-unified-driver-common | archlinux | aur | 1.00.39-11 | yes | 2026-11-01 | [details](https://packages.pysio.online/packages/archlinux/samsung-unified-driver-common/) |
| samsung-unified-driver-printer | archlinux | aur | 1.00.39-11 | yes | 2026-11-01 | [details](https://packages.pysio.online/packages/archlinux/samsung-unified-driver-printer/) |
| samsung-unified-driver-scanner | archlinux | aur | 1.00.39-11 | yes | 2026-11-01 | [details](https://packages.pysio.online/packages/archlinux/samsung-unified-driver-scanner/) |
| slidev-cli | archlinux | aur | 53.5.2-1 | yes | 2026-12-24 | [details](https://packages.pysio.online/packages/archlinux/slidev-cli/) |
| sparkle-bin | archlinux | aur | 1.26.11-1 | yes | 2026-12-04 | [details](https://packages.pysio.online/packages/archlinux/sparkle-bin/) |
| storcli | archlinux | aur | 007.3811.0000-1 | yes | 2026-12-24 | [details](https://packages.pysio.online/packages/archlinux/storcli/) |
| supergfxctl | archlinux | aur | 5.2.7-3 | yes | 2026-12-26 | [details](https://packages.pysio.online/packages/archlinux/supergfxctl/) |
| visual-studio-code-bin | archlinux | aur | 1.151.1-2 | yes | 2026-12-24 | [details](https://packages.pysio.online/packages/archlinux/visual-studio-code-bin/) |
| vscodium-bin | archlinux | aur | 1.143.17232-1 | yes | 2026-12-24 | [details](https://packages.pysio.online/packages/archlinux/vscodium-bin/) |
| vscodium-bin-marketplace | archlinux | aur | 1.76.0-1 | yes | 2026-12-24 | [details](https://packages.pysio.online/packages/archlinux/vscodium-bin-marketplace/) |
| wakatime | archlinux | aur | 2.28.5-2 | yes | 2026-12-24 | [details](https://packages.pysio.online/packages/archlinux/wakatime/) |
| xmtr-bin | archlinux | aur | 0.4.4-1 | yes | 2026-12-24 | [details](https://packages.pysio.online/packages/archlinux/xmtr-bin/) |
| y-cruncher | archlinux | aur | 0.8.7.9547-1 | yes | 2026-12-24 | [details](https://packages.pysio.online/packages/archlinux/y-cruncher/) |
| yubico-authenticator | archlinux | aur | 7.5.2-1 | yes | 2026-12-15 | [details](https://packages.pysio.online/packages/archlinux/yubico-authenticator/) |
| zashboard-bin | archlinux | aur | 3.30.0-1 | yes | 2026-12-24 | [details](https://packages.pysio.online/packages/archlinux/zashboard-bin/) |
| zensmu-bin | archlinux | aur | 0.13.17-1 | yes | 2026-12-24 | [details](https://packages.pysio.online/packages/archlinux/zensmu-bin/) |
| zulu-17-bin | archlinux | aur | 17.0.21.1-1 | yes | 2026-12-23 | [details](https://packages.pysio.online/packages/archlinux/zulu-17-bin/) |
| zulu-21-bin | archlinux | aur | 21.0.13.1-1 | yes | 2026-11-23 | [details](https://packages.pysio.online/packages/archlinux/zulu-21-bin/) |
| ddns-go | deb | nfpm | 6.18.5-1 | yes | 2026-12-27 | [details](https://packages.pysio.online/packages/deb/ddns-go/) |
| ecapture | deb | nfpm | 2.12.2-1 | yes | 2026-12-27 | [details](https://packages.pysio.online/packages/deb/ecapture/) |
| oxidns | deb | nfpm | 1.7.1-1 | yes | 2026-12-27 | [details](https://packages.pysio.online/packages/deb/oxidns/) |
| q-dns | deb | nfpm | 0.19.12-1 | yes | 2026-12-27 | [details](https://packages.pysio.online/packages/deb/q-dns/) |
| storcli | deb | nfpm | 007.3811.0000-1 | no | 2026-12-27 | [details](https://packages.pysio.online/packages/deb/storcli/) |
| vento | deb | nfpm | 8-1 | yes | 2026-12-27 | [details](https://packages.pysio.online/packages/deb/vento/) |
| vkpeak | deb | nfpm | 20260527-1 | yes | 2026-12-27 | [details](https://packages.pysio.online/packages/deb/vkpeak/) |
| wakatime-cli | deb | nfpm | 2.28.5-1 | yes | 2026-12-27 | [details](https://packages.pysio.online/packages/deb/wakatime-cli/) |
| y-cruncher | deb | nfpm | 0.8.7.9547-1 | yes | 2026-12-27 | [details](https://packages.pysio.online/packages/deb/y-cruncher/) |
<!-- PACKAGE_TABLE:END -->

The table above is regenerated automatically after every publish — don't edit the content between the markers by hand.
