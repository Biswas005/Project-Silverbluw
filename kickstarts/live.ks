lang en_US.UTF-8
keyboard us
timezone Asia/Kolkata --utc
rootpw --lock
selinux --enforcing
firewall --enabled
services --enabled=NetworkManager,sshd
network --bootproto=dhcp --hostname=mysilverblue-live
bootloader --timeout=1
zerombr
clearpart --none --initlabel

repo --name=fedora --baseurl=https://download.fedoraproject.org/pub/fedora/linux/releases/44/Everything/x86_64/os/
repo --name=updates --baseurl=https://download.fedoraproject.org/pub/fedora/linux/updates/44/Everything/x86_64/
repo --name=rpmfusion-free --baseurl=https://download1.rpmfusion.org/free/fedora/releases/44/Everything/x86_64/os/
repo --name=rpmfusion-nonfree --baseurl=https://download1.rpmfusion.org/nonfree/fedora/releases/44/Everything/x86_64/os/
repo --name=brave-browser --baseurl=https://brave-browser-rpm-release.s3.brave.com/x86_64/
repo --name=vscode --baseurl=https://packages.microsoft.com/yumrepos/vscode
repo --name=onlyoffice --baseurl=https://download.onlyoffice.com/repo/centos/main/noarch/

%packages
@workstation-product-environment
toolbox
flatpak
podman
cockpit
cockpit-podman
git
vim
htop
fastfetch
vlc
steam
steam-devices
code
brave-browser
onlyoffice-desktopeditors
-locales-fr
-firefox
-firefox-langpacks
%end

%post --log=/root/ks-post.log
cat > /etc/os-release <<'OSR'
NAME="MySilverblue Live"
VERSION="44"
ID=fedora
VERSION_ID=44
PRETTY_NAME="MySilverblue Live 44"
OSR
%end
