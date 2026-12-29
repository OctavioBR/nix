# Tablet mode (screen folded all the way back). How it behaves: docs/plasma.md
{ pkgs, user, ... }:
let
  apps = "/run/current-system/sw/share/applications";

  # KWin runs a single input method: fcitx5 (home/plasma.nix) for the physical
  # keyboard, or an on-screen keyboard. Swap them when KWin enters or leaves
  # tablet mode. KWin restarts the input method as soon as kwinrc changes.
  tabletInputMethod = pkgs.writeShellApplication {
    name = "tablet-input-method";
    runtimeInputs = [
      pkgs.glib
      pkgs.kdePackages.kconfig
      pkgs.systemd
    ];
    text = ''
      key=(--file kwinrc --group Wayland --key InputMethod)

      sync_input_method() {
        local mode wanted
        # Fails while KWin is starting or restarting. Its return triggers a new sync.
        mode=$(busctl --user get-property org.kde.KWin /org/kde/KWin \
          org.kde.KWin.TabletModeManager tabletMode) || return 0

        case "$mode" in
          "b true") wanted=${apps}/org.kde.plasma.keyboard.desktop ;;
          "b false") wanted=${apps}/org.fcitx.Fcitx5.desktop ;;
          *) return 0 ;;
        esac

        if [ "$(kreadconfig6 "''${key[@]}")" != "$wanted" ]; then
          echo "tablet mode: $mode, input method: $wanted"
          kwriteconfig6 --notify "''${key[@]}" "$wanted"
        fi
      }

      # Prints a line at startup, on each signal and when KWin comes or goes.
      gdbus monitor --session --dest org.kde.KWin --object-path /org/kde/KWin |
        while read -r _; do sync_input_method; done
    '';
  };
in
{
  # Accelerometer readings over D-Bus. KWin rotates the screen with them, by
  # default only in tablet mode.
  hardware.sensor.iio.enable = true;

  home-manager.users.${user} = {
    # Long-press a letter for its accents, globe key to switch language
    programs.plasma.configFile.plasmakeyboardrc.General.enabledLocales = "en_US,pt_BR";

    # `journalctl --user -b -u tablet-input-method`
    systemd.user.services.tablet-input-method = {
      Unit = {
        Description = "Use the on-screen keyboard in tablet mode";
        PartOf = [ "graphical-session.target" ];
        After = [ "graphical-session.target" ];
      };
      Service = {
        ExecStart = "${tabletInputMethod}/bin/tablet-input-method";
        Restart = "always";
        RestartSec = 2;
      };
      Install.WantedBy = [ "graphical-session.target" ];
    };
  };
}
