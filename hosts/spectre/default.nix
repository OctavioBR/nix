# Notebook
{
  inputs,
  pkgs,
  lib,
  user,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    ./tablet.nix
    inputs.lanzaboote.nixosModules.lanzaboote
  ];

  networking.hostName = "spectre";
  system.stateVersion = "26.11";

  services.fprintd = {
    enable = true;
    enablePam = false;
  };

  home-manager.users.${user}.programs.plasma = {
    input.touchpads = [
      {
        name = "ELAN07CE:00 04F3:32C8 Touchpad";
        vendorId = "04f3";
        productId = "32c8";
        naturalScroll = true;
        accelerationProfile = "none";
        scrollSpeed = 0.3;
        rightClickMethod = "twoFingers";
      }
    ];
    configFile.kwinrc.Xwayland.Scale = 1.7;
  };

  boot.loader.systemd-boot.enable = lib.mkForce false;
  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/var/lib/sbctl";
  };
  environment.systemPackages = [ pkgs.sbctl ];

  boot.initrd.luks.devices."luks-e1b58b34-1271-41e0-a71d-86569a1a6a4a".crypttabExtraOpts = [
    "tpm2-device=auto"
  ];

  # Intel BE200 Wi-Fi (iwlwifi) fails to come back after suspend.
  # Keep PCIe power management off and recover the card if resume fails.
  # boot.kernelPackages = lib.mkForce pkgs.linuxPackages; # LTS kernel may avoid regressions
  boot.kernelParams = [
    "pcie_aspm=off"
    "pcie_port_pm=off"
  ];
  networking.networkmanager.wifi.powersave = false;

  # Reset the PCI device if wlo1 is missing or unavailable after resume.
  # `journalctl -b -u wifi-pci-reset`
  systemd.services.wifi-pci-reset = {
    description = "Recover Wi-Fi after failed resume";

    wantedBy = [ "sleep.target" ];
    before = [ "sleep.target" ];

    unitConfig = {
      DefaultDependencies = false;
      StopWhenUnneeded = true;
    };

    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;

      ExecStart = "${pkgs.coreutils}/bin/true";

      ExecStop = pkgs.writeShellScript "wifi-recover" ''
        set -eu
        export LC_ALL=C

        device=/sys/bus/pci/devices/0000:01:00.0
        nmcli=${pkgs.networkmanager}/bin/nmcli

        ${pkgs.coreutils}/bin/sleep 2

        if [ "$($nmcli radio wifi)" != "enabled" ]; then
          exit 0
        fi

        if [ -e /sys/class/net/wlo1 ]; then
          state=$($nmcli -g GENERAL.STATE device show wlo1)

          case "$state" in
            "20 ("*) ;;
            *)
              echo "Wi-Fi available: $state. Skipping reset."
              exit 0
              ;;
          esac
        fi

        echo "Wi-Fi unavailable. Recovering PCI device."

        if [ -e "$device/remove" ]; then
          echo 1 > "$device/remove"
          ${pkgs.coreutils}/bin/sleep 2
        fi

        echo 1 > /sys/bus/pci/rescan
      '';
    };
  };
}
