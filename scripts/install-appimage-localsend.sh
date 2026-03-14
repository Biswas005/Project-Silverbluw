#!/usr/bin/env bash
set -euxo pipefail

LS_VERSION="1.17.0"
install -d /opt/localsend /usr/local/bin /usr/share/applications
curl -fL "https://github.com/localsend/localsend/releases/download/v${LS_VERSION}/LocalSend-${LS_VERSION}-linux-x86-64.AppImage" \
  -o /opt/localsend/LocalSend.AppImage
chmod +x /opt/localsend/LocalSend.AppImage
cat > /usr/local/bin/localsend <<'WRAP'
#!/usr/bin/env bash
exec /opt/localsend/LocalSend.AppImage "$@"
WRAP
chmod +x /usr/local/bin/localsend
cat > /usr/share/applications/localsend.desktop <<'DESK'
[Desktop Entry]
Type=Application
Name=LocalSend
Exec=/usr/local/bin/localsend
Icon=network-workgroup
Terminal=false
Categories=Network;FileTransfer;
StartupNotify=true
DESK
