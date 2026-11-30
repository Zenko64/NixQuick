{
  description = "NixQuick: simple multi-host NixOS config";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:nix-community/stylix/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.1.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    caelestia-shell = {
      url = "github:caelestia-dots/shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, ... }@inputs:
    let
      # Build one machine from its folder in ./hosts
      mkHost =
        name: system:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs; };
          modules = [
            ./modules
            ./hosts/${name}
            { networking.hostName = name; }
          ];
        };
    in
    {
      # Add a machine: create hosts/<name>/default.nix and list it here.
      # Apply with: sudo nixos-rebuild switch --flake .#<name>
      nixosConfigurations = {
        desktop = mkHost "desktop" "x86_64-linux";
        server = mkHost "server" "x86_64-linux";
      };
    };
}
