# systemd user units

MPD and the MPRIS bridge both ship their own user units, so normally you just
enable them:

```sh
systemctl --user enable --now mpd.service
systemctl --user enable --now mpd-mpris.service
```

## The reboot gotcha

If you bind these to `default.target` and your session manager relinks user
units during login activation, the units can end up **enabled but not started**
after a reboot: activation happens *after* `default.target` has already been
reached, so nothing pulls them in.

Binding them to the graphical session target instead fixes it, because that
target is started by the compositor itself, i.e. after activation.

The drop-ins that do this for Hyprland ship in the stow package, so
`stow -t ~ mpd-hykr` already put them at:

```
~/.config/systemd/user/mpd.service.d/hyprland.conf
~/.config/systemd/user/mpd-mpris.service.d/hyprland.conf
```

Reload and re-enable so the new `WantedBy` takes effect:

```sh
systemctl --user daemon-reload
systemctl --user reenable mpd.service mpd-mpris.service
```

Make sure Hyprland actually starts the target, via `hyprland.conf`:

```conf
exec-once = systemctl --user start hyprland-session.target
```

On another compositor, swap `hyprland-session.target` for whatever your
session uses (`sway-session.target`, `graphical-session.target`, ...).
