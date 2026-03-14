#!/usr/bin/env bash
set -euxo pipefail

if [[ -z "${AOCC_RPM_URL:-}" ]]; then
  echo "AOCC_RPM_URL not set; skipping AOCC install"
  exit 0
fi

install -d /var/cache/mysilverblue
curl -fL "$AOCC_RPM_URL" -o /var/cache/mysilverblue/aocc.rpm
if [[ -n "${AOCC_RPM_SHA256:-}" ]]; then
  echo "${AOCC_RPM_SHA256}  /var/cache/mysilverblue/aocc.rpm" | sha256sum -c -
fi
rpm-ostree install /var/cache/mysilverblue/aocc.rpm
