{ user, ... }:
{
  imports = [
    ./packages.nix
    ./shell.nix
    ./git.nix
    ./terminals.nix
    ./tools.nix
  ];

  home.username = user;
  home.homeDirectory = "/home/${user}";
  home.stateVersion = "26.11"; # set once, never bump it

  xdg.enable = true;
  programs.home-manager.enable = true;
}
