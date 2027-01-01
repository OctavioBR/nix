{ lib, pkgs, ... }:
let
  waylandIme = "--enable-wayland-ime --wayland-text-input-version=3";
in
{
  home.packages = with pkgs; [
    # Term tools
    tree
    htop
    zip
    unzip
    jq
    yq-go
    bat
    wget
    wl-clipboard # `pbcopy` alias (native Wayland clipboard)
    cmatrix
    siege
    fastfetch

    # Languages
    nodejs
    pnpm
    bun
    go
    jdk
    gradle
    python3
    uv

    # Cloud / infra
    awscli2
    google-cloud-sdk
    terraform
    auth0-cli
    datadog-pup
    # Kubernetes
    kubectl
    kubernetes-helm
    k9s
    k3d
    kind
    krew
    kubectl-neat

    # AI tooling
    unstable.claude-code
    unstable.opencode
    unstable.codex
    bubblewrap

    # Dev tools
    act
    hugo
    nvd
    nixfmt

    # GUI
    bibata-cursors
    unstable.vscode
    kitty
    ghostty
    (brave.override { commandLineArgs = waylandIme; })
    (chromium.override { commandLineArgs = waylandIme; })
    kdePackages.filelight
    kdePackages.kate
    kdePackages.kamoso

    # Fonts
    fira-code
    nerd-fonts.meslo-lg
    noto-fonts
    noto-fonts-color-emoji
    noto-fonts-cjk-sans
  ];

  # Global npm CLIs unavaliable in nixpkgs. They go in ~/.npm-packages (by .npmrc).
  # Update them with `npm update -g`.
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
