# Myco node configs

## Fresh SD card setup

1. Flash Armbian minimal, boot, connect to private wifi.
2. Bootstrap SSH keys (needs internet, do this before anything else):
   ```bash
   mkdir -p ~/.ssh && chmod 700 ~/.ssh
   curl -s https://github.com/toridotzip.keys >> ~/.ssh/authorized_keys
   chmod 600 ~/.ssh/authorized_keys
   ```
3. Clone `myco-conf` repo to `~/myco-conf`.
4. Install any packages needed ahead of time (avahi-daemon, nginx, etc.) — no internet after install.sh runs.
5. Run `install.sh` — symlinks configs, masks wpa_supplicant/systemd-resolved, sets up nginx, applies netplan.
6. Reboot.
7. Copy image files into `/srv/images`.
8. Run the manifest script to generate `manifest.json`.
9. Verify from a client device:
   - Connect to `{hostname}` SSID
   - `ping {hostname}.local`
   - `ssh etcvi@{hostname}.local`
   - Confirm nginx serves images/manifest.json correctly
10. Push any local config changes back to the repo via a laptop connected to the AP (Pi has no internet post-setup).
