#!/usr/bin/env bash
# Deploy myco AP config onto a fresh Armbian install
set -euo pipefail

HOSTNAME="laccaria"
REPO_DIR="$HOME/myco-conf/$HOSTNAME"
USER_NAME="etcvi"

echo "==> Symlinking config files into /etc"
sudo ln -sf "$REPO_DIR/hostapd.conf"   /etc/hostapd/hostapd.conf
sudo ln -sf "$REPO_DIR/hostapd.accept" /etc/hostapd/hostapd.accept
sudo ln -sf "$REPO_DIR/dnsmasq.conf"   /etc/dnsmasq.conf
sudo ln -sf "$REPO_DIR/01-netcfg.yaml"  /etc/netplan/01-netcfg.yaml

echo "==> Setting ownership and permissions on repo source files"
sudo chown "$USER_NAME:$USER_NAME" "$REPO_DIR/hostapd.conf"
sudo chmod 600 "$REPO_DIR/hostapd.conf"

sudo chown "$USER_NAME:$USER_NAME" "$REPO_DIR/hostapd.accept"
sudo chmod 644 "$REPO_DIR/hostapd.accept"

sudo chown "$USER_NAME:$USER_NAME" "$REPO_DIR/dnsmasq.conf"
sudo chmod 644 "$REPO_DIR/dnsmasq.conf"

sudo chown "$USER_NAME:$USER_NAME" "$REPO_DIR/01-netcfg.yaml"
sudo chmod 600 "$REPO_DIR/01-netcfg.yaml"

echo "==> Masking wpa_supplicant and systemd-resolved"
sudo systemctl stop wpa_supplicant 2>/dev/null || true
sudo systemctl disable wpa_supplicant 2>/dev/null || true
sudo systemctl mask wpa_supplicant 2>/dev/null || true

sudo systemctl disable --now systemd-resolved
sudo systemctl mask systemd-resolved

echo "==> Fixing /etc/resolv.conf after masking"
sudo rm -f /etc/resolv.conf
echo "nameserver 127.0.0.1" | sudo tee /etc/resolv.conf > /dev/null

echo "==> Adding hostname to /etc/hosts to avoid sudo resolution warnings"
if ! grep -qxF "127.0.1.1 $HOSTNAME" /etc/hosts; then
    echo "127.0.1.1 $HOSTNAME" | sudo tee -a /etc/hosts > /dev/null
fi

echo "==> Writing systemd ordering drop-in for hostapd"
sudo mkdir -p /etc/systemd/system/hostapd.service.d
sudo tee /etc/systemd/system/hostapd.service.d/override.conf > /dev/null <<'EOF'
[Unit]
After=sys-subsystem-net-devices-wlan0.device
Wants=sys-subsystem-net-devices-wlan0.device
EOF

echo "==> Writing systemd ordering drop-in for dnsmasq"
sudo mkdir -p /etc/systemd/system/dnsmasq.service.d
sudo tee /etc/systemd/system/dnsmasq.service.d/override.conf > /dev/null <<'EOF'
[Unit]
After=hostapd.service systemd-networkd.service systemd-networkd-wait-online.service
Wants=systemd-networkd-wait-online.service
Requires=hostapd.service
EOF

echo "==> Reloading systemd and enabling services"
sudo systemctl daemon-reload
sudo systemctl enable hostapd
sudo systemctl enable dnsmasq
sudo systemctl enable systemd-networkd

echo "==> Applying netplan config"
sudo netplan generate
sudo netplan apply

echo "==> Done. Reboot to confirm everything starts cleanly:"
echo "    sudo reboot"
