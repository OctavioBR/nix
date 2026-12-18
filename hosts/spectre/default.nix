# Notebook
{
  imports = [ ./hardware-configuration.nix ];

  networking.hostName = "spectre";
  system.stateVersion = "26.11";

  hardware.bluetooth.enable = true;
}
