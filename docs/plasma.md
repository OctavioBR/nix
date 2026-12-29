# KDE Plasma

[plasma-manager](https://github.com/nix-community/plasma-manager) sets up the desktop: keyboard, theme, wallpaper, panel, power and lock screen.

| What | Where |
|---|---|
| Settings shared by both machines | `home/plasma.nix` |
| Touchpad and Xwayland scale | `hosts/spectre/default.nix` |
| Tablet mode: rotation and on-screen keyboard | `hosts/spectre/tablet.nix` |
| Wallpaper (desktop and lock screen) | `home/files/plasma/wallpaper.jpg` |
| Avatar, login screen keyboard | `nixos/default.nix`, `nixos/files/avatar.png` |

Caps Lock is an extra Ctrl, and Shift+Caps Lock is the regular Caps Lock. This is set twice, for the desktop and for the login screen, so change both.

## Tablet mode (spectre)

Folding the screen all the way back puts KWin in tablet mode:

- **Rotation**: the screen follows the accelerometer. System Settings > Display can change this to always or never.
- **On-screen keyboard**: opens when a text field is tapped by touch or pen, not by mouse. Long-press a letter for its accents, and use the globe key to switch between English (`ç` is a long press on `c`) and Portuguese (`ç` has its own key).

KWin runs only one input method at a time, so the `tablet-input-method` user service swaps fcitx5 (which types `ç` on the physical keyboard) for Plasma Keyboard in tablet mode, and back.

If something doesn't react to folding:

```sh
busctl --user get-property org.kde.KWin /org/kde/KWin org.kde.KWin.TabletModeManager tabletMode
journalctl --user -b -u tablet-input-method
monitor-sensor --accel # orientation as the screen is turned
```

## Applying changes

Run `nixos-rebuild switch`, then log out and back in: theme, wallpaper and panel are applied at login.

- **Changes made in System Settings are not saved to this repo.** Keyboard, shortcuts, power, window decoration and lock screen go back to the declared values on the next switch. Settings that aren't declared are left alone.
- **Theme, wallpaper and panel are only reapplied when their Nix config changes.** Until then, changes made by hand stay.
- **The panel is replaced, not merged.** Changing any panel or wallpaper setting rebuilds the whole panel at the next login, and widgets added by hand are lost. Declare the ones worth keeping.

To force everything to be reapplied at the next login:

```sh
rm ~/.local/share/plasma-manager/last_run_*
```

## Capturing a change made in System Settings

`rc2nix` prints the current KDE settings as Nix. Run it before and after the change, and compare:

```sh
nix run github:nix-community/plasma-manager > /tmp/before.nix
# change the setting in System Settings
nix run github:nix-community/plasma-manager > /tmp/after.nix
diff /tmp/before.nix /tmp/after.nix
```

Copy the new lines to `home/plasma.nix`, using a dedicated option instead of `configFile` when there is [one](https://nix-community.github.io/plasma-manager/options.html). The panel is not included in the output: its settings are in `~/.config/plasma-org.kde.plasma.desktop-appletsrc`.

## Before the first switch on a machine already in use

The first login replaces the existing panel, so keep a copy of the KDE settings:

```sh
mkdir -p ~/kde-backup && cp -a ~/.config/{k*rc,kdeglobals,plasma*,power*rc} ~/kde-backup/
```

## Set by hand

Widgets inside the system tray can't be configured from Nix. Set these again whenever the panel is rebuilt:

- Battery: show percentage
- Weather: location (also kept out because this repo is public)
