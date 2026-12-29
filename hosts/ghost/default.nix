# Desktop
{ lib, pkgs, ... }:
{
  imports = [ ./hardware-configuration.nix ];

  networking.hostName = "ghost";
  system.stateVersion = "26.11";

  # NVIDIA 580 does not build against the Linux 7.4 DRM API.
  boot.kernelPackages = lib.mkForce pkgs.linuxPackages;

  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    branch = "legacy_580";
    open = false;
    modesetting.enable = true;
  };
}
