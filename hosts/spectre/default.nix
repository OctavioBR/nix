# Notebook
{
  imports = [
    ../common.nix
    ./hardware-configuration.nix
  ];

  networking.hostName = "spectre";
  system.stateVersion = "26.11"; # the NixOS release this host was installed with; never bump it

  hardware.bluetooth.enable = true;
}
