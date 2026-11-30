# Desktop basics. Turned on when any desktop is enabled:
#
#   local.desktop.cosmic.enable = true;
#   local.desktop.hyprland.enable = true;   # both can be on; pick at login
{ config, lib, pkgs, ... }:
let
  cfg = config.local.desktop;
in
{
  imports = [
    ./cosmic.nix
    ./hyprland
    ./greeter.nix
    ./theme.nix
  ];

  options.local.desktop.enable = lib.mkOption {
    type = lib.types.bool;
    default = cfg.cosmic.enable || cfg.hyprland.enable;
    readOnly = true;
    description = "True when any desktop is enabled.";
  };

  config = lib.mkIf cfg.enable {
    networking.networkmanager.enable = true;
    hardware.bluetooth.enable = lib.mkDefault true;

    services.pipewire = {
      enable = true;
      pulse.enable = true;
    };
    services.gvfs.enable = true;
    services.udisks2.enable = true;
    services.upower.enable = true;
    programs.dconf.enable = true;

    fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];

    # Native Wayland for Electron/Chromium apps
    environment.sessionVariables.NIXOS_OZONE_WL = "1";

    home-manager.sharedModules = [
      ./fastfetch.nix
      {
        xdg.userDirs = {
          enable = true;
          createDirectories = true;
        };
      }
    ];
  };
}
