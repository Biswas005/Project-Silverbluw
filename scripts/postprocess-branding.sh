#!/usr/bin/env bash
set -euxo pipefail

install -d /etc/skel/Desktop
cat > /etc/skel/Desktop/Install-Homebrew.desktop <<'DESK'
[Desktop Entry]
Type=Application
Name=Install Homebrew
Exec=sh -lc '/usr/local/share/mysilverblue/homebrew-install.sh'
Icon=utilities-terminal
Terminal=true
Categories=System;
DESK
chmod +x /etc/skel/Desktop/Install-Homebrew.desktop
