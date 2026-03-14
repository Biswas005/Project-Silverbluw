#!/usr/bin/env bash
set -euxo pipefail

# Homebrew is user-owned. We stage the install script and a helper message.
install -d /usr/local/share/mysilverblue
curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh \
  -o /usr/local/share/mysilverblue/homebrew-install.sh
chmod +x /usr/local/share/mysilverblue/homebrew-install.sh
cat > /etc/profile.d/homebrew-hint.sh <<'HINT'
if [ -x /home/linuxbrew/.linuxbrew/bin/brew ]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi
HINT
