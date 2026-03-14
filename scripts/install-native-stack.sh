#!/usr/bin/env bash
set -euxo pipefail

# Flatpak support and common remotes.
if ! flatpak remote-list | grep -q '^flathub'; then
  flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo || true
fi

# Ensure brew dependencies and desktop niceties exist.
rpm-ostree install \
  ca-certificates \
  glibc-langpack-en \
  hostname \
  procps-ng \
  shadow-utils \
  util-linux \
  tar \
  gzip \
  unzip
