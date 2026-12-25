# LumenOS live KDE image, composed from Fedora's maintained KDE spin kickstart.
# The result is Fedora-derived during the transition; LumenOS is not yet an independent base.
%include FEDORA_KDE_KICKSTART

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
mkdir -p /etc/skel/.config /usr/share/backgrounds/lumen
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
%end
