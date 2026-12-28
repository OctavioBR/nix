# KDE Plasma, through plasma-manager. How it behaves: docs/plasma.md
# Settings for one machine only live in hosts/<name>/default.nix.
{ inputs, pkgs, ... }:
let
  # Interpolated on purpose: a bare path would point into the flake's own store
  # path, which changes on every commit and makes the panel rebuild each time.
  wallpaper = "${./files/plasma/wallpaper.jpg}";
in
{
  imports = [ inputs.plasma-manager.homeModules.plasma-manager ];

  programs.plasma = {
    enable = true;
    overrideConfig = false;

    input.keyboard = {
      layouts = [
        {
          layout = "us";
          variant = "intl";
        }
      ];
      options = [ "caps:ctrl_shifted_capslock" ];
    };

    shortcuts."KDE Keyboard Layout Switcher"."Switch to Next Keyboard Layout" = [ ];

    workspace = {
      theme = "breeze-dark";
      colorScheme = "BreezeDark";
      iconTheme = "breeze-dark";
      cursor.theme = "Bibata-Modern-Ice";
      windowDecorations = {
        library = "org.kde.kwin.aurorae";
        theme = "kwin4_decoration_qml_plastik";
      };
      inherit wallpaper;
    };
    kscreenlocker.appearance = { inherit wallpaper; };

    powerdevil = {
      AC = {
        turnOffDisplay = {
          idleTimeout = 1800;
          idleTimeoutWhenLocked = 300;
        };
        autoSuspend.idleTimeout = 3600;
      };
      battery = {
        dimDisplay.idleTimeout = 300;
        turnOffDisplay = {
          idleTimeout = 600;
          idleTimeoutWhenLocked = 120;
        };
        autoSuspend.idleTimeout = 1800;
        powerButtonAction = "sleep";
      };
    };

    configFile.kwinrc.Wayland.InputMethod = "/run/current-system/sw/share/applications/org.fcitx.Fcitx5.desktop";

    panels = [
      {
        location = "bottom";
        height = 36;
        lengthMode = "fill";
        opacity = "adaptive";
        floating = false;
        # "Floating: applets only", which has no option of its own
        extraSettings = "panel.floatingApplets = true;";
        widgets = [
          {
            kickoff = {
              icon = "nix-snowflake";
              compactDisplayStyle = true;
              settings.General.switchCategoryOnHover = true;
            };
          }
          "org.kde.plasma.pager"
          {
            name = "org.kde.plasma.taskmanager";
            config.General = {
              groupingStrategy = 0; # don't group
              showOnlyCurrentScreen = true;
              launchers = [
                "preferred://filemanager"
                "preferred://browser"
                "applications:com.mitchellh.ghostty.desktop"
              ];
            };
          }
          {
            name = "org.kde.plasma.systemmonitor.cpu";
            config = {
              Appearance = {
                chartFace = "org.kde.ksysguard.linechart";
                showTitle = false;
                title = "Total CPU Use";
              };
              SensorColors."cpu/all/usage" = "61,174,233";
              Sensors = {
                highPrioritySensorIds = builtins.toJSON [ "cpu/all/usage" ];
                lowPrioritySensorIds = builtins.toJSON [
                  "cpu/all/cpuCount"
                  "cpu/all/coreCount"
                ];
                totalSensors = builtins.toJSON [ "cpu/all/usage" ];
              };
            };
          }
          {
            name = "io.github.platforges.aiusage";
            config.Appearance = {
              claudeColor = "#D97757";
              compactMode = true;
              showBothProviders = true;
            };
          }
          "org.kde.plasma.marginsseparator"
          {
            systemTray.items.hidden = [
              "org.kde.merkuro.contact.applet"
              "org.kde.plasma.brightness"
              "org.kde.plasma.clipboard"
            ];
          }
          "org.kde.plasma.digitalclock"
          "org.kde.plasma.showdesktop"
        ];
      }
    ];
  };

  # Settings of the AI usage widget's daemon. Its settings page replaces this
  # link with a regular file, so force the link back on every switch.
  xdg.configFile."plasmoid-aiusage/config.yaml" = {
    force = true;
    text = ''
      codexEnabled: true
    '';
    onChange = ''
      ${pkgs.systemd}/bin/systemctl --user try-reload-or-restart plasmoid-aiusage.service || true
    '';
  };
}
