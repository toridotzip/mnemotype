# Myco Node Configs

## Install

Symlink to relevant places:

```
sudo ln -sf ~/myco-conf/HOSTNAME/hostapd.conf /etc/hostapd/hostapd.conf
sudo ln -sf ~/myco-conf/HOSTNAME/hostapd.accept /etc/hostapd/hostapd.accept
sudo ln -sf ~/myco-conf/HOSTNAME/dnsmasq.conf /etc/dnsmasq.conf
sudo ln -sf ~/myco-conf/HOSTNAME/01-netcfg.yaml /etc/netplan/01-netcfg.yaml
```

Fix permissions for dnsmasq:

```
sudo chown etcvi:etcvi
chmod 644
```

And for the rest:

```
sudo chown etcvi:etcvi
chmod 600
```

## Systemd Dropins

For hostapd:

```
sudo systemctl edit hostapd

[Unit]
After=sys-subsystem-net-devices-wlan0.device
Wants=sys-subsystem-net-devices-wlan0.device
```

For dnsmasq:

```
sudo systemctl edit dnsmasq

[Unit]
After=hostapd.service systemd-networkd.service
Requires=hostapd.service
Wants=systemd-networkd-wait-online.service
After=systemd-networkd-wait-online.service
```

## Possible Issues

The Pi 3 A+ wifi chip doesn't support ACS. Manually pick a channel.

Dnsmasq had a port conflict on 53 with systemd-resolved, so resolved needs to be disabled.


