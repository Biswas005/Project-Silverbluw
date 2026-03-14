# Custom Fedora Silverblue 44 GitHub-built distro

This repository builds a custom **Fedora Silverblue 44–based** image, publishes it to **GHCR**, and then builds an **Anaconda installer ISO** from that image.

It also contains an **experimental live ISO** workflow built with `livemedia-creator`. The live ISO path is included because you explicitly asked for both an installer ISO and a live system ISO, but the Atomic Desktop side currently does **not** have an official live ISO pipeline, so the live ISO workflow here is best treated as an advanced / experimental path.

## What is included

- Fedora Silverblue 44 base
- Anaconda installer ISO build
- Experimental live ISO build
- Custom distro name / icon / wallpapers placeholder
- Custom kernel rebuild pipeline that replaces Fedora's `hp-wmi.c` with your `drivers/hp-wmi.c`
- Toolbox preinstalled
- Flatpak support enabled
- Podman + GUI through Cockpit + cockpit-podman
- VS Code RPM repo integration
- Brave RPM repo integration
- Steam native RPM from RPM Fusion
- VLC native RPM
- ONLYOFFICE desktop editors
- LocalSend installed as a non-Flatpak native wrapper around the official AppImage
- Homebrew bootstrap
- rustup bootstrap service on first boot for the first regular user created during install
- AOCC install helper hook
- RPM Fusion free/nonfree enabled
- NVIDIA proprietary driver packages via RPM Fusion

## Important limitation before you use it

Your actual `hp-wmi.c` replacement file is **not bundled here**, because you did not upload it in this chat. Put your real file at:

```text
drivers/hp-wmi.c
```

The workflow already knows how to consume that file.

## Repo structure

- `Containerfile` — main Silverblue-derived image build
- `.github/workflows/build-container-and-installer.yml` — builds image + installer ISO
- `.github/workflows/build-live-iso.yml` — experimental live ISO
- `.github/workflows/build-custom-kernel.yml` — rebuilds Fedora kernel with your `hp-wmi.c`
- `scripts/` — helper scripts used during image build and ISO creation
- `config/` — installer and package configuration
- `branding/` — distro naming and icon assets
- `drivers/hp-wmi.c` — drop in your replacement driver here

## What you need to change

### 1. Add your real driver file

Replace:

```text
drivers/hp-wmi.c
```

with your real source.

### 2. Add a distro icon

Replace:

```text
branding/mydistro-logo.png
branding/mydistro-symbolic.svg
```

with your own assets.

### 3. Set repository variables / secrets

Set these in GitHub:

- `Settings -> Actions -> General -> Workflow permissions` → allow read/write for packages and contents
- optional secret: `AOCC_RPM_URL`
- optional secret: `AOCC_RPM_SHA256`

If you do not set AOCC secrets, the image still builds; AOCC is simply skipped.

## Outputs

### Main workflow

Produces:

- `anaconda-iso`
- checksum files
- container image pushed to GHCR

### Kernel workflow

Produces:

- custom Fedora kernel RPMs
- repository metadata

### Live workflow

Produces:

- experimental live ISO artifact

## Design choice

This repo is opinionated:

- immutable host via Silverblue container image
- custom kernel packaged separately and layered in the image
- native RPMs preferred over Flatpaks where you explicitly asked for that
- Flatpak still enabled by default for general support

## Recommended order

1. Push this repo to GitHub
2. Commit your real `drivers/hp-wmi.c`
3. Run `Build custom kernel`
4. Run `Build Silverblue image + installer ISO`
5. Optionally run `Build experimental live ISO`

## Notes on specific apps

- **LocalSend**: upstream Linux downloads exist, but Fedora-native RPM packaging is not consistently provided upstream, so this repo wraps the official AppImage into a native desktop launcher.
- **rustup**: installed on first boot for the first real user because rustup is fundamentally user-scoped.
- **NVIDIA**: provided through RPM Fusion `akmod-nvidia` and related packages.
- **Steam**: installed from RPM Fusion native package, not Flatpak.

## If the live ISO fails

That is the part most likely to need adjustment. Keep the bootc/installer path as the primary supported path.
