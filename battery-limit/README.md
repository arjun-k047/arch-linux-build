# battery-limit

Stops charging at 80%, which slows battery wear on a laptop that is mostly
plugged in. It adds one systemd service that sets the limit at every boot.

## Will it work on my laptop?

Only if this prints a number:

```sh
cat /sys/class/power_supply/BAT*/charge_control_end_threshold
```

Many ASUS, ThinkPad and some other laptops support it.

## Use

```sh
sudo ./install.sh
sudo ./uninstall.sh    # charges to 100% again
```

For another limit, run `sudo systemctl edit battery-limit` and add:

```ini
[Service]
Environment=LIMIT=60
```

Then `sudo systemctl restart battery-limit`.
