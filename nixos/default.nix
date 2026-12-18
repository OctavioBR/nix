# Shared by every machine. Per-host bits live in hosts/<name>/default.nix.
{ pkgs, user, ... }:
{
  # Boot: UEFI + systemd-boot (the NixOS installer default)
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;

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

  nixpkgs.config.allowUnfree = true;

  networking.networkmanager.enable = true;
  time.timeZone = "America/Sao_Paulo";
  # English UI, Brazilian formats (dates, numbers, currency, paper, units)
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "pt_BR.UTF-8";
    LC_IDENTIFICATION = "pt_BR.UTF-8";
    LC_MEASUREMENT = "pt_BR.UTF-8";
    LC_MONETARY = "pt_BR.UTF-8";
    LC_NAME = "pt_BR.UTF-8";
    LC_NUMERIC = "pt_BR.UTF-8";
    LC_PAPER = "pt_BR.UTF-8";
    LC_TELEPHONE = "pt_BR.UTF-8";
    LC_TIME = "pt_BR.UTF-8";
  };

  # Desktop: KDE Plasma 6 on Wayland
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };
  services.desktopManager.plasma6.enable = true;
  # X11 too: keeps the Plasma X11 session, and hosts' videoDrivers live here
  services.xserver = {
    enable = true;
    xkb.layout = "us";
    xkb.variant = "";
  };
  services.printing.enable = true;

  # Audio: PipeWire (with PulseAudio and 32-bit ALSA compatibility)
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  programs.firefox.enable = true;

  # octavio ALL=(ALL) NOPASSWD: ALL
  security.sudo.wheelNeedsPassword = false;

  # chsh -s $(which zsh)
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
