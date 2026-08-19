# _mnemotype.md_

## Background

_mnemotype.md_ is an art project composed in parallel with a research paper interrogating the influence of consolidated infrastructure on diverse online existence. The artwork, which functions as an exemplary alternative to platform-based networks, consists of a prototypical offline network in which each hosted file also contains the instructions necessary to replicate the network. _mnemotype.md_ is also this file.

For further reading, as well as digital copies of the research paper, please visit:

	https://viewport.tori.zip/

## Setup

To achieve maximum resilience and hardware-agnosticity, the actual shape of the network is quite simple, consisting of a wireless access point running a basic web server. Files are listed in a manifest file and accessed via http requests. The following install guide, and the related installation script, are written for an installation on Raspberri Pi hardware running Armbian, but should work just as well in any other Linux environment. Recommended hardware at the point of writing is the Raspberry Pi 3 A+, which is more than capable for these purposes, compact in form factor, and reasonably affordable.

It is recommended to read through all installation steps before beginning installation.

1. To get started, flash Armbian minimal onto your installation medium, in this case a micro-SD card.
2. Insert the SD card into your device, boot the device, and connect to it physically to proceed with the setup.
3. Connect your device to a private WiFi network, and add your ssh keys to the list of authorized keys, to allow for remote connection.
4. Install git, if not already available. On Armbian, use the following command:

```bash
apt install git
```

5. Clone (download) the repository to your device with the following command:

```bash
git clone https://github.com/toridotzip/mnemotype.git
```

6. Edit the `install.sh` file with the hostname of your device, your username, and the path to the repository you cloned, if it's not in your home directory.
7. Grant the installation script executable permission:

```bash
sudo chmod +x install.sh
```

6. Execute `install.sh` with: `./install.sh`. This will fetch the necessary packages, create symbolic links of the required configs, mask wpa_supplicant/systemd-resolved, set up nginx, and apply the netplan configuration.
7. Wait for reboot.
8. Verify from a client device:
	 - Can you see your new access point and connect to it?
	 - Can you ssh into your device, if you're connected to its access point?
9. If your answer to the previous questions is yes, you are done with the installation!

Following this, you can now move any files you would like to host into `/srv/node-data`. Once your files are in place, simply execute `manifest.py` once to create your file manifest.
