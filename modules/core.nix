# Base settings shared by every host.
{ inputs, config, ... }:
{
  imports = [ inputs.home-manager.nixosModules.home-manager ];

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
    substituters = [ "https://nix-community.cachix.org" ];
    trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  nixpkgs.config.allowUnfree = true;

  networking.firewall = {
    enable = true;
    allowPing = true;
  };

  security.rtkit.enable = true;
  security.polkit.enable = true;
  zramSwap.enable = true;

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs; };
    # Every home follows the host's stateVersion.
    sharedModules = [ { home.stateVersion = config.system.stateVersion; } ];
  };
}
