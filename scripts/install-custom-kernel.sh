#!/usr/bin/env bash
set -euxo pipefail

shopt -s nullglob
rpms=(/tmp/local-kernel-repo/*.rpm)
if (( ${#rpms[@]} == 0 )); then
  echo "No custom kernel RPMs staged; skipping kernel override"
  exit 0
fi
rpm-ostree override replace /tmp/local-kernel-repo/*.rpm
