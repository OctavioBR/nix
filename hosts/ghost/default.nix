# Desktop
{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [ ./hardware-configuration.nix ];

  networking.hostName = "ghost";
  system.stateVersion = "26.11";

  # The GTX 1080 (Pascal) needs NVIDIA 580 legacy branch, an out-of-tree module that new kernel series can break.
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    # Copy of legacy_580 from nixpkgs master, which builds on Linux 7.4.
    # Once nixos-26.11 has 580.196.11 with this patch, replace `package` with `branch = "legacy_580"`.
    package = config.boot.kernelPackages.nvidiaPackages.mkDriver {
      version = "580.196.11";
      sha256_64bit = "sha256-/8mehS0xzA0B0kajU3TI/xgDW0rbMo6tTNBu+HjaxX4=";
      sha256_aarch64 = "sha256-OEmotMtzovJ/jjGL6z+Dm9ClpbVqyS89yykymgvGzAQ=";
      openSha256 = "sha256-A2N5vzN2ytANW/XN7JxdnGeGK3hl/TTJTwr7NdUPg+E=";
      settingsSha256 = "sha256-ofNYUxXGOtC5F1X1C04pd/3JFV931ovWDatkiId9nzA=";
      persistencedSha256 = "sha256-cb0YHUtOg7LCXVzfak6j567DW2SN3tTReFMOL/QT7Zc=";
      patches = [
        (pkgs.fetchurl {
          url = "https://raw.githubusercontent.com/NixOS/nixpkgs/022683979910d3ccab0d36af8193bc4b2c63a6ff/pkgs/os-specific/linux/nvidia-x11/legacy580-compat.patch";
          hash = "sha256-wQsyjR7lay0em10PDfs5CutpJ93lqQvtq3X0IvogujA=";
        })
      ];
    };
    open = false;
    modesetting.enable = true;
  };
}
