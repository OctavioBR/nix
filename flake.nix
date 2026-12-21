{
  description = "Octávio's NixOS workstation and home-manager config";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Personal fork of the pure prompt (adds AWS profile + kube context).
    # Not a flake: just pinned source, updated with `nix flake update pure`.
    pure = {
      url = "github:OctavioBR/pure";
      flake = false;
    };
  };

  outputs =
    { nixpkgs, home-manager, ... }@inputs:
    let
      system = "x86_64-linux";
      user = "octavio";

      mkHost =
        name:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs user; };
          modules = [
            ./nixos
            ./hosts/${name}
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "hm-bak";
                extraSpecialArgs = { inherit inputs user; };
                users.${user} = import ./home;
              };
            }
          ];
        };
    in
    {
      # Full machine: `sudo nixos-rebuild switch --flake .#ghost` (or .#spectre)
      nixosConfigurations = nixpkgs.lib.genAttrs [ "ghost" "spectre" ] mkHost;

      # Home only, for any Linux with Nix installed:
      # `nix run home-manager/release-26.11 -- switch --flake .#octavio`
      homeConfigurations.${user} = home-manager.lib.homeManagerConfiguration {
        pkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };
        extraSpecialArgs = { inherit inputs user; };
        modules = [ ./home ];
      };

      formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt;
    };
}
