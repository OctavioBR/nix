{ pkgs, ... }:
{
  # Everything the old README installed via apt, curl|bash, tarballs and
  # third-party apt repos. Language runtimes are a single, nixpkgs-tracked version
  # each (no nvm / sdkman / tfswitch): `nix flake update` moves them forward.
  # For a project that needs a specific version, use a per-project devShell
  # (flake.nix + direnv) instead of a global version manager.
  home.packages = with pkgs; [
    # apt basics
    tree
    htop
    zip
    unzip
    jq
    yq-go # mikefarah/yq (was a tarball in /opt)
    bat # no batcat rename needed on Nix
    wget
    wl-clipboard # `pbcopy` alias (native Wayland clipboard)
    cmatrix # `matrix` alias
    siege

    # Languages: replaces nvm, sdkman, /usr/local/go and python3.13-venv
    nodejs # current LTS; corepack ships with it
    pnpm
    bun
    go
    jdk # current LTS
    gradle
    python3 # `python3 -m venv` works out of the box

    # Cloud / infra
    awscli2
    google-cloud-sdk
    terraform # tfswitch dropped
    pulumi-bin

    # Kubernetes
    kubectl
    kubernetes-helm
    k9s
    k3d
    kind
    krew
    kubectl-neat # replaces `kubectl krew install neat`

    # AI tooling (the nixpkgs builds update with `nix flake update`, not by themselves)
    claude-code
    opencode

    # GUI
    vscode
    kitty
    ghostty

    # Fonts. README: fira-code; ghostty/kitty use MesloLGS Nerd Font Mono
    fira-code
    nerd-fonts.meslo-lg
  ];

  fonts.fontconfig.enable = true;
}
