# Notebook
{ inputs, pkgs, lib, ... }:
{
  imports = [
    ./hardware-configuration.nix
    inputs.lanzaboote.nixosModules.lanzaboote
  ];

  networking.hostName = "spectre";
  system.stateVersion = "26.11";

  hardware.bluetooth.enable = true;

  # Secure Boot with our own keys (`sudo sbctl create-keys`, then
  # `sbctl enroll-keys --microsoft` in Setup Mode). Lanzaboote replaces
  # systemd-boot, which nixos/default.nix enables for every host.
  boot.loader.systemd-boot.enable = lib.mkForce false;
  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/var/lib/sbctl";
  };
  environment.systemPackages = [ pkgs.sbctl ];

  # Unlock LUKS with the TPM, sealed to PCR 7 (Secure Boot state and keys):
  # `sudo systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs=7 /dev/nvme0n1p6`
  # The passphrase stays enrolled as a fallback.
  boot.initrd.luks.devices."luks-e1b58b34-1271-41e0-a71d-86569a1a6a4a".crypttabExtraOpts = [
    "tpm2-device=auto"
  ];

  # Intel BE200 Wi-Fi (iwlwifi) fails to come back after suspend.
  # Keep PCIe power management off, and reset the card around sleep.
  # boot.kernelPackages = lib.mkForce pkgs.linuxPackages; # LTS kernel may avoid regressions
  boot.kernelParams = ["pcie_aspm=off" "pcie_port_pm=off"];
  networking.networkmanager.wifi.powersave = false;

  # Remove the Wi-Fi card from the PCI bus before sleep and rescan after resume.
  # `journalctl -b -u wifi-pci-reset`
  systemd.services.wifi-pci-reset = {
    description = "Reset Wi-Fi PCI device on suspend/resume";

    wantedBy = [ "sleep.target" ];
    before = [ "sleep.target" ];

    unitConfig = {
      DefaultDependencies = false;
      StopWhenUnneeded = true;
    };

    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;

      # 0000:01:00.0 is the Wi-Fi card on spectre (wlo1).
      ExecStart = pkgs.writeShellScript "wifi-remove" ''
        device=/sys/bus/pci/devices/0000:01:00.0
        if [ -e "$device/remove" ]; then
          echo 1 > "$device/remove"
        fi
      '';

      ExecStop = pkgs.writeShellScript "wifi-rescan" ''
        ${pkgs.coreutils}/bin/sleep 3
        echo 1 > /sys/bus/pci/rescan
      '';
    };
  };
}
