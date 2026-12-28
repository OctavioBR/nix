{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Where this repo is cloned. Files that apps rewrite themselves are symlinked
  # straight to the checkout (not the read-only store): edits made from the app
  # (Claude /config, htop F2, micro `set`) show up as a git diff here.
  repo = "${config.home.homeDirectory}/Code/github.com/octaviobr/nix";
  live = path: config.lib.file.mkOutOfStoreSymlink "${repo}/home/files/${path}";
in
{
  # SSH: the private key stays a plain file in ~/.ssh, outside this repo and the
  # Nix store, protected by a passphrase. The system ssh-agent (hosts/common.nix)
  # asks for the passphrase on first use and keeps the key for the session.
  home.file.".ssh/id_ed25519.pub".source = ./files/ssh/id_ed25519.pub;
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."*" = {
      ServerAliveInterval = 1200;
      ServerAliveCountMax = 3;
      IdentityFile = "~/.ssh/id_ed25519";
      AddKeysToAgent = "yes";
    };
  };

  # Keep ~/.ssh private on every switch (ssh refuses keys others can read)
  home.activation.sshPermissions = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run chmod 700 "$HOME/.ssh"
    for key in "$HOME"/.ssh/id_*; do
      case "$key" in *.pub) ;; *) [ -f "$key" ] && run chmod 600 "$key" ;; esac
    done
  '';

  # GPG: public key imported declaratively. The old pinentry pointed at the
  # Windows/WSL gpg4win binary; Qt fits KDE.
  programs.gpg = {
    enable = true;
    publicKeys = [
      {
        source = ./files/gpg/pubkey.asc;
        trust = 5;
      }
    ];
  };
  services.gpg-agent = {
    enable = true;
    defaultCacheTtl = 34560000;
    maxCacheTtl = 34560000;
    pinentry.package = pkgs.pinentry-qt;
  };

  xdg.configFile."autostart/1password.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=1Password
    Exec=1password --silent
    Icon=1password
    Terminal=false
  '';

  # Claude Code: settings.json is rewritten by Claude itself, so it stays mutable.
  # Auth (~/.claude/.credentials.json) is not managed: run `claude` and log in once.
  home.file.".claude/settings.json".source = live "claude/settings.json";
  home.file.".claude/AGENTS.md".source = ./files/claude/AGENTS.md;
  home.file.".claude/CLAUDE.md".source = ./files/claude/CLAUDE.md;
  # Unbinds Ctrl+J (newline) so VS Code can toggle its panel from the chat input.
  home.file.".claude/keybindings.json".source = ./files/claude/keybindings.json;
  home.file.".claude/statusline-command.sh".source = ./files/claude/statusline-command.sh;

  xdg.configFile."htop/htoprc".source = live "htop/htoprc";
  xdg.configFile."micro/settings.json".source = live "micro/settings.json";
  xdg.configFile."micro/bindings.json".source = ./files/micro/bindings.json;

  xdg.configFile."k9s/config.yaml".source = ./files/k9s/config.yaml;
  xdg.configFile."k9s/aliases.yaml".source = ./files/k9s/aliases.yaml;
  xdg.configFile."k9s/views.yaml".source = ./files/k9s/views.yaml;
  xdg.configFile."k9s/skins".source = ./files/k9s/skins;

  home.file.".siege/siege.conf".source = ./files/siege/siege.conf;
}
