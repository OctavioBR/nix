# Desktop
{
  imports = [ ./hardware-configuration.nix ];

  networking.hostName = "ghost";
  system.stateVersion = "26.11";

  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    branch = "legacy_580";
    open = false;
    modesetting.enable = true;
  };
}
