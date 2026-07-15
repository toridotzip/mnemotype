#!/usr/bin/env bash
# Deploy myco AP config onto a fresh Armbian install
set -euo pipefail

HOSTNAME="phellodon"
REPO_DIR="$HOME/myco-conf"
USER_NAME="etcvi"

echo "-> Upgrading default packages and removing old/unused packages"
sudo apt update && sudo apt upgrade -y && sudo apt autoremove && sudo apt autoclean

echo "-> Installing required packages (hostapd, dnsmasq, nginx)"
sudo apt -y install hostapd dnsmasq nginx avahi-daemon libnss-mdns

echo "-> Symlinking config files into /etc"
sudo ln -sf "$REPO_DIR/$HOSTNAME/hostapd.conf"   /etc/hostapd/hostapd.conf
sudo ln -sf "$REPO_DIR/$HOSTNAME/hostapd.accept" /etc/hostapd/hostapd.accept
sudo ln -sf "$REPO_DIR/$HOSTNAME/dnsmasq.conf"   /etc/dnsmasq.conf
sudo ln -sf "$REPO_DIR/$HOSTNAME/01-netcfg.yaml"  /etc/netplan/01-netcfg.yaml
sudo rm -f /etc/nginx/sites-enabled/default
sudo ln -sf "$REPO_DIR/default" /etc/nginx/sites-enabled/default

echo "-> Setting ownership and permissions on repo source files"
sudo chown "$USER_NAME:$USER_NAME" "$REPO_DIR/$HOSTNAME/hostapd.conf"
sudo chmod 600 "$REPO_DIR/$HOSTNAME/hostapd.conf"

sudo chown "$USER_NAME:$USER_NAME" "$REPO_DIR/$HOSTNAME/hostapd.accept"
sudo chmod 644 "$REPO_DIR/$HOSTNAME/hostapd.accept"

sudo chown "$USER_NAME:$USER_NAME" "$REPO_DIR/$HOSTNAME/dnsmasq.conf"
sudo chmod 644 "$REPO_DIR/$HOSTNAME/dnsmasq.conf"

sudo chown "$USER_NAME:$USER_NAME" "$REPO_DIR/$HOSTNAME/01-netcfg.yaml"
sudo chmod 600 "$REPO_DIR/$HOSTNAME/01-netcfg.yaml"

sudo chown "$USER_NAME:$USER_NAME" "$REPO_DIR/default"
sudo chmod 644 "$REPO_DIR/default"

echo "-> Masking wpa_supplicant and systemd-resolved"
sudo systemctl stop wpa_supplicant 2>/dev/null || true
sudo systemctl disable wpa_supplicant 2>/dev/null || true
sudo systemctl mask wpa_supplicant 2>/dev/null || true

sudo systemctl disable --now systemd-resolved
sudo systemctl mask systemd-resolved

echo "-> Fixing /etc/resolv.conf after masking"
sudo rm -f /etc/resolv.conf
echo "nameserver 127.0.0.1" | sudo tee /etc/resolv.conf > /dev/null

echo "==> Setting hostname entry in /etc/hosts"
if grep -q "^127\.0\.1\.1" /etc/hosts; then
    sudo sed -i "s/^127\.0\.1\.1.*/127.0.1.1 $HOSTNAME/" /etc/hosts
else
    echo "127.0.1.1 $HOSTNAME" | sudo tee -a /etc/hosts > /dev/null
fi

echo "-> Writing systemd ordering drop-in for hostapd"
sudo mkdir -p /etc/systemd/system/hostapd.service.d
sudo tee /etc/systemd/system/hostapd.service.d/override.conf > /dev/null <<'EOF'
[Unit]
After=sys-subsystem-net-devices-wlan0.device
Wants=sys-subsystem-net-devices-wlan0.device
EOF

echo "-> Writing systemd ordering drop-in for dnsmasq"
sudo mkdir -p /etc/systemd/system/dnsmasq.service.d
sudo tee /etc/systemd/system/dnsmasq.service.d/override.conf > /dev/null <<'EOF'
[Unit]
After=hostapd.service systemd-networkd.service systemd-networkd-wait-online.service
Wants=systemd-networkd-wait-online.service
Requires=hostapd.service
EOF

echo "-> Unmasking hostapd"
sudo systemctl unmask hostapd.service

echo "-> Creating webserver folder structure"
sudo mkdir -p /srv/node-data/images
sudo chown -R "$USER_NAME:www-data" /srv/node-data
sudo chmod -R 750 /srv/node-data

echo "-> Validating nginx config and restarting service"
sudo nginx -t
sudo systemctl restart nginx

echo "-> Reloading systemd and enabling services"
sudo systemctl daemon-reload
sudo systemctl enable hostapd
sudo systemctl enable dnsmasq
sudo systemctl enable systemd-networkd
sudo systemctl enable avahi-daemon
sudo systemctl enable nginx

echo "-> Applying netplan config"
sudo mv /etc/netplan/30-wifis-dhcp.yaml /etc/netplan/30-wifis-dhcp.yaml.bak
sudo netplan generate
sudo netplan apply

echo "-> Done. Rebooting to confirm everything starts cleanly."
sudo reboot
