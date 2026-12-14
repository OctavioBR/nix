# Desktop
{
  imports = [
    ../common.nix
    ./hardware-configuration.nix
  ];

  networking.hostName = "ghost";
  system.stateVersion = "26.11"; # the NixOS release this host was installed with; never bump it
}
