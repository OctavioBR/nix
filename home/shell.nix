{
  config,
  lib,
  inputs,
  ...
}:
let
  home = config.home.homeDirectory;
in
{
  # Was ~/.zshenv. Exported for all login sessions via hm-session-vars.sh.
  home.sessionVariables = {
    TERM = "xterm-256color";
    SSH_KEY_PATH = "${home}/.ssh/id_ed25519";
    MICRO_TRUECOLOR = "1";
    LESSCHARSET = "utf-8";
    EDITOR = "micro";
    ALTERNATE_EDITOR = "micro";

    # Global installs live in $HOME because the Nix store is read-only
    NPM_PACKAGES = "${home}/.npm-packages";
    BUN_INSTALL = "${home}/.bun";
    PNPM_HOME = "${home}/.local/share/pnpm";
    GOPATH = "${home}/go";
  };

  # Dropped from the old PATH: nvm, sdkman, /usr/local/go/bin, ~/bin (tfswitch),
  # ~/.opencode/bin and ~/.pulumi/bin, which are now Nix packages.
  home.sessionPath = [
    "${home}/.local/bin" # pip --user / pipx
    "${home}/.npm-packages/bin"
    "${home}/.bun/bin"
    "${home}/.local/share/pnpm/bin"
    "${home}/go/bin"
    "${home}/.krew/bin"
  ];

  home.file.".npmrc".source = ./files/npm/npmrc;

  programs.zsh = {
    enable = true;
    # With home.stateVersion >= 26.05 the zsh files live in ~/.config/zsh
    # (home-manager writes a tiny ~/.zshenv that sets ZDOTDIR).
    dotDir = "${config.xdg.configHome}/zsh";
    enableCompletion = true; # picks up kubectl/helm/kind/gh/... completions from their packages
    syntaxHighlighting.enable = true;

    history = {
      path = "${home}/.zsh_history";
      size = 10000;
      save = 10000;
      append = true;
    };

    envExtra = ''
      [ -s "$BUN_INSTALL/_bun" ] && source "$BUN_INSTALL/_bun"
      [ -s "$HOME/.secretenv" ] && source "$HOME/.secretenv"
    '';

    initContent = lib.mkMerge [
      (lib.mkOrder 550 ''
        # Use the managed Pure prompt symlink so compaudit checks its secure parent.
        fpath+=("${config.xdg.configHome}/zsh/pure")
      '')
      # Before fzf's integration (order 910) so fzf owns Ctrl-R, as with ~/.fzf.zsh before
      (lib.mkOrder 900 ''
        source "${config.xdg.configHome}/zsh/aliases.sh"
        source "${config.xdg.configHome}/zsh/ohmyzsh.sh"
      '')
      ''
        REPORTTIME=3

        autoload -Uz promptinit; promptinit
        prompt pure

        # The only completion not shipped as a zsh site-function by its package
        (( $+commands[npm] )) && source <(npm completion)
      ''
    ];
  };

  # Your function/alias/keybinding files, kept as plain shell
  xdg.configFile."zsh/aliases.sh".source = ./files/zsh/aliases.sh;
  xdg.configFile."zsh/ohmyzsh.sh".source = ./files/zsh/ohmyzsh.sh;
  xdg.configFile."zsh/pure".source = "${inputs.pure}";

  # Replaces `[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh`
  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };
}
