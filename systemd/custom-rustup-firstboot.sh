#!/usr/bin/env bash
set -euxo pipefail

install -d /var/lib/mysilverblue
users=$(awk -F: '$3 >= 1000 && $1 != "nobody" { print $1 ":" $6 }' /etc/passwd || true)

if [[ -z "$users" ]]; then
  exit 0
fi

while IFS=: read -r user home; do
  [[ -n "$user" ]] || continue
  [[ -d "$home" ]] || continue
  if [[ ! -x "$home/.cargo/bin/rustup" ]]; then
    su - "$user" -c 'curl https://sh.rustup.rs -sSf | sh -s -- -y --profile default'
  fi
done <<< "$users"

touch /var/lib/mysilverblue/rustup-firstboot.done
