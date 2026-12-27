{ pkgs, ... }:
let
  # Plasma owns its panel config and numbers widgets differently per machine,
  # so go through its scripting API. Retries until the panel has loaded.
  panelWidgets = pkgs.writeShellScript "plasma-panel-widgets" ''
    for _ in {1..30}; do
      out=$(${pkgs.kdePackages.qttools}/bin/qdbus org.kde.plasmashell /PlasmaShell \
        org.kde.PlasmaShell.evaluateScript "$(<${./files/plasma/panel-widgets.js})" 2>&1)
      [[ $out == *"panel-widgets: ok"* ]] && exit 0
      ${pkgs.coreutils}/bin/sleep 1
    done
    echo "could not set up the panel widgets: $out" >&2
    exit 1
  '';
in
{
  systemd.user.services.plasma-panel-widgets = {
    Unit = {
      Description = "Set up the Plasma panel widgets";
      After = [ "plasma-plasmashell.service" ];
      PartOf = [ "graphical-session.target" ];
      ConditionEnvironment = "XDG_CURRENT_DESKTOP=KDE";
    };
    Service = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = panelWidgets;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  # The widget's settings page replaces this link with a regular file, so force
  # the link back on every switch.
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
