# LumenOS Fedora-based live image kickstart.
# This is a transitional Fedora-derived image, not yet a from-scratch Lumen base.
text
lang en_US.UTF-8
keyboard --vckeymap=us --xlayouts='us'
timezone UTC --utc
network --bootproto=dhcp --device=link --activate
firewall --enabled
selinux --enforcing
bootloader --timeout=5 --append="quiet rhgb"
rootpw --lock
user --name=lumen --groups=wheel --password=$6$LumenOSPreview$REPLACE_AT_BUILD --iscrypted --gecos="LumenOS Preview User"
services --enabled=NetworkManager,sshd --disabled=kdump
reboot

# Keep the initial image modest; optional software belongs in the software center.
%packages --excludedocs
@kde-desktop-environment
kernel
kernel-modules
kernel-modules-extra
sddm
plasma-workspace
plasma-desktop
konsole
dolphin
systemd
NetworkManager
firewalld
sudo
dnf5
dracut
grub2-efi-x64
shim-x64
efibootmgr
plymouth
plymouth-system-theme
xorg-x11-server-Xwayland
mesa-dri-drivers
mesa-vulkan-drivers
linux-firmware
flatpak
udisks2
upower
pipewire
wireplumber
alsa-sof-firmware
bash-completion
curl
wget
git
vim-minimal
%end

%post --erroronfail --log=/root/lumen-post.log
set -eux
cat > /etc/os-release <<'EOF'
NAME="LumenOS"
PRETTY_NAME="LumenOS Preview (Fedora 45 base)"
ID=lumenos
ID_LIKE="fedora"
VERSION="0.1.0-preview"
VERSION_ID="0.1.0"
VERSION_CODENAME="aurora"
PLATFORM_ID="platform:f45"
ANSI_COLOR="0;33"
HOME_URL="https://github.com/ftrevino739-ctrl/LumenOS"
DOCUMENTATION_URL="https://github.com/ftrevino739-ctrl/LumenOS"
SUPPORT_URL="https://github.com/ftrevino739-ctrl/LumenOS/issues"
BUG_REPORT_URL="https://github.com/ftrevino739-ctrl/LumenOS/issues"
EOF
cat > /etc/issue <<'EOF'
LumenOS Preview
Liquid Glass · Black & Gold
Fedora 45 technology base
EOF
echo "LumenOS Preview" > /etc/hostname
mkdir -p /etc/skel/.config
cat > /etc/skel/.config/kdeglobals <<'EOF'
[General]
ColorScheme=Lumen

[Colors:Window]
BackgroundNormal=24,24,25
ForegroundNormal=235,232,224

[Colors:Selection]
BackgroundNormal=179,143,75
ForegroundNormal=18,18,18
EOF
cat > /etc/skel/.config/plasmarc <<'EOF'
[Theme]
name=lumen
EOF
# Ensure the live environment never inherits Kubuntu branding.
rm -f /etc/apt/sources.list
rm -rf /etc/apt/sources.list.d
%end
