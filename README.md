# battery-popup

Pop up a colored terminal **card** whenever your laptop battery crosses a charge
threshold — in either direction (discharging *or* charging). Each card shows a
gauge bar, severity colors, and a live 30-second countdown. Low levels (≤ 10%)
open a bigger window with a **flashing CRITICAL** title.

Default thresholds: **80 / 60 / 40 / 20 / 10 / 5 %**.

It runs as a lightweight **per-user systemd timer** that polls once a minute —
no daemon, no dependencies beyond `xterm` and `systemd`.

![severity colors: green BATTERY, amber LOW BATTERY, red flashing CRITICAL](#)

## Install

### Quick (any distro, per-user, no root)

```sh
curl -fsSL https://raw.githubusercontent.com/ArbmanX/battery-popup/main/install.sh | bash
```

This installs to `~/.local/bin`, drops the systemd user units in
`~/.config/systemd/user`, and enables the timer.

### Debian / MX / Ubuntu (.deb)

Download the `.deb` from the [latest release](https://github.com/ArbmanX/battery-popup/releases/latest), then:

```sh
sudo apt install ./battery-popup_*.deb
# then enable it for your user (not as root):
systemctl --user daemon-reload
systemctl --user enable --now battery-popup.timer
```

### From source

```sh
git clone https://github.com/ArbmanX/battery-popup.git
cd battery-popup
./install.sh                 # per-user, enables the timer
# or, system-wide:
sudo make install            # installs to /usr; users enable the timer themselves
```

## Test it without draining the battery

Seed the saved level just above a threshold, then run once:

```sh
echo 79 > "${XDG_RUNTIME_DIR:-/tmp}/battery-popup.last" && battery-popup
```

With your current charge ≥ 80 %, that fires the "crossed 80 %" card. Seed `9`
to preview the big flashing **CRITICAL** card.

## Configuration

Override via environment variables:

| Variable             | Default               | Meaning                              |
|----------------------|-----------------------|--------------------------------------|
| `BATTERY_THRESHOLDS` | `80 60 40 20 10 5`    | Space-separated trigger levels       |
| `BATTERY_PATH`       | first `…/BAT*`        | sysfs battery directory              |

To set them for the timer:

```sh
systemctl --user edit battery-popup.service
# add, e.g.:
# [Service]
# Environment=BATTERY_THRESHOLDS=90 50 20 10
```

## How it works

A `oneshot` service runs `battery-popup` every minute. The script records the
last-seen percentage in `$XDG_RUNTIME_DIR/battery-popup.last`, compares it to
the current reading, and for every threshold crossed (either direction) spawns
an `xterm` via `systemd-run --scope` so the window outlives the service. The
same binary, called with `--show`, renders the card inside that window.

## Manage

```sh
systemctl --user list-timers battery-popup.timer   # next run
systemctl --user disable --now battery-popup.timer # turn off
journalctl --user -u battery-popup.service          # logs
```

## Uninstall

```sh
# per-user install:
curl -fsSL https://raw.githubusercontent.com/ArbmanX/battery-popup/main/uninstall.sh | bash
# or from a checkout: ./uninstall.sh
# .deb install:
sudo apt remove battery-popup
```

## License

MIT — see [LICENSE](LICENSE).
