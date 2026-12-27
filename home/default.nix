{ user, ... }:
{
  imports = [
    ./packages.nix
    ./shell.nix
    ./git.nix
    ./terminals.nix
    ./tools.nix
    ./input.nix
    ./plasma.nix
  ];

  home.username = user;
  home.homeDirectory = "/home/${user}";
  home.stateVersion = "26.11";

  xdg.enable = true;
  programs.home-manager.enable = true;
}
