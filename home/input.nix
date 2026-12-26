{ lib, pkgs, ... }:
{
  # fcitx5 composes through xkbcommon, which reads this file.
  home.file.".XCompose".text = ''
    include "%L"

    <dead_acute> <c> : "ç" ccedilla
    <dead_acute> <C> : "Ç" Ccedilla
  '';

  # KWin must launch fcitx5 (System Settings > Keyboard > Virtual Keyboard),
  # so hide the XDG autostart entry, which would start a second copy.
  xdg.configFile."autostart/org.fcitx.Fcitx5.desktop".text = ''
    [Desktop Entry]
    Hidden=true
  '';

  # kwinrc is rewritten by System Settings, so set this one key instead of
  # owning the file. Takes effect on the next login.
  home.activation.kwinInputMethod = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file kwinrc --group Wayland \
      --key InputMethod /run/current-system/sw/share/applications/org.fcitx.Fcitx5.desktop
  '';

  home.activation.plasmaCursor = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file kcminputrc --group Mouse \
      --key cursorTheme Bibata-Modern-Ice
  '';
}
