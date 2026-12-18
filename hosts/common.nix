# Shared by every machine. Per-host bits live in hosts/<name>/default.nix.
{ pkgs, user, ... }:
{
  # Boot: UEFI + systemd-boot (the NixOS installer default)
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = [
      "root"
      user
    ];
    auto-optimise-store = true;
  };
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };
  # terraform (BSL), vscode and claude-code are unfree
  nixpkgs.config.allowUnfree = true;

  networking.networkmanager.enable = true;
  time.timeZone = "America/Sao_Paulo";
  i18n.defaultLocale = "en_US.UTF-8";

  # Desktop: KDE Plasma 6 on Wayland (same as the Debian box)
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };
  services.desktopManager.plasma6.enable = true;
  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  # README: `octavio ALL=(ALL) NOPASSWD: ALL`
  security.sudo.wheelNeedsPassword = false;

  # README: `chsh -s $(which zsh)`; system-level zsh is needed for login shells
  # and for completions of system packages.
  programs.zsh.enable = true;

  # Support native Linux binaries bundled with VS Code extensions (e.g. Claude Code).
  programs.nix-ld.enable = true;

  # README: Docker CE from docker's apt repo + `usermod -aG docker`
  virtualisation.docker.enable = true;

  # ssh-agent per user session: the key's passphrase is asked once (KDE's
  # ksshaskpass, which can keep it in KWallet), then cached for the session.
  programs.ssh.startAgent = true;

  # 1Password app + `op` CLI, for secrets read at runtime, never at build time
  # (anything evaluated by Nix lands world-readable in /nix/store).
  # In the app: Settings > Developer > "Integrate with 1Password CLI".
  programs._1password.enable = true;
  programs._1password-gui = {
    enable = true;
    polkitPolicyOwners = [ user ];
  };

  users.users.${user} = {
    isNormalUser = true;
    description = "Octávio Richter";
    shell = pkgs.zsh;
    extraGroups = [
      "wheel"
      "networkmanager"
      "docker"
    ];
  };

  environment.systemPackages = with pkgs; [
    git
    curl
    wget
    micro
  ];
}
