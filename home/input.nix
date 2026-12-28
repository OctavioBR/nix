{
  # fcitx5 composes through xkbcommon, which reads this file.
  home.file.".XCompose".text = ''
    include "%L"

    <dead_acute> <c> : "ç" ccedilla
    <dead_acute> <C> : "Ç" Ccedilla
  '';

  # KWin launches fcitx5 (set in plasma.nix), so hide the XDG autostart entry,
  # which would start a second copy.
  xdg.configFile."autostart/org.fcitx.Fcitx5.desktop".text = ''
    [Desktop Entry]
    Hidden=true
  '';
}
