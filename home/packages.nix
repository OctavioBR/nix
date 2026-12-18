{ lib, pkgs, ... }:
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
    uv # also gives uvx; replaces the ~/.local/bin install

    # Cloud / infra
    awscli2
    google-cloud-sdk
    terraform # tfswitch dropped
    pulumi-bin
    auth0-cli # was /opt/auth0
    datadog-pup # Datadog's `pup` CLI (was /opt/pup)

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
    codex # was a global npm package
    # Dev tools (were binaries in /opt)
    act
    hugo

    # GUI
    vscode
    kitty
    ghostty
    brave
    chromium
    kdePackages.filelight
    kdePackages.kate
    kdePackages.kamoso

    # Fonts. README: fira-code; ghostty/kitty use MesloLGS Nerd Font Mono
    fira-code
    nerd-fonts.meslo-lg
    noto-fonts
    noto-fonts-color-emoji
    noto-fonts-cjk-sans
  ];

  # Global npm CLIs that nixpkgs doesn't package. They go to ~/.npm-packages (the
  # prefix in .npmrc), outside the store. Only missing ones are installed, so a
  # switch needs no network once they're there; update them with `npm update -g`.
  home.activation.npmGlobals = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    export PATH="${pkgs.nodejs}/bin:$PATH"
    prefix="$HOME/.npm-packages"
    for pkg in cf clerk lighthouse; do
      if [ ! -d "$prefix/lib/node_modules/$pkg" ]; then
        run npm install -g --prefix "$prefix" "$pkg" \
          || echo "npm: could not install $pkg, run the switch again when online" >&2
      fi
    done
  '';

  fonts.fontconfig.enable = true;
}
