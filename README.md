# Myco node configs

## Fresh SD card setup

1. Flash Armbian minimal, the exact version depends on your hardware.
2. Boot, connect physically to device ( with screen/keyboard)
3. Connect to a private wifi network, and add your ssh keys to the list of authorized keys for remote connection.
4. Clone this repository to your hardware.

   `git clone https://github.com/toridotzip/myco-conf.git`
   
5. Edit `install.sh` with the hostname of your device, your username, and the path to the repository you cloned, if it's not in your home directory.
6. Run `install.sh`. This will fetch the necessary packages, symlink required configs, mask wpa_supplicant/systemd-resolved, set up nginx, and apply the netplan configuration.
7. Wait for reboot.
8. Verify from a client device:
   - Can you see your access point and connect to it?
   - Can you ssh into your device if you're connected to its access point?
9. If yes, you're done! 
