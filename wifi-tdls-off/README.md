# wifi-tdls-off

Turns TDLS off each time Wi-Fi connects. TDLS lets two devices on the same network
talk directly. On some cards, such as the MediaTek MT7921, a failed TDLS setup can
stall the whole connection. Normal Wi-Fi does not need it.

Try this only if your Wi-Fi freezes when you copy files to a phone or another
device on the same network.

It adds one NetworkManager script,
`/etc/NetworkManager/dispatcher.d/90-disable-tdls`.

## Needs

`networkmanager` with `wpa_supplicant` (the default on Arch, not iwd). The service
`NetworkManager-dispatcher` has to be enabled.

## Use

```sh
sudo ./install.sh
sudo ./uninstall.sh
```

Reconnect to Wi-Fi, then check:

```sh
journalctl -b -t disable-tdls
```

After uninstalling, reconnect to Wi-Fi to turn TDLS back on.
