# Bootloader, Secure Boot and boot splash.
#
#   local.boot.secureBoot = true;  # Lanzaboote instead of plain systemd-boot
#   local.boot.splash = true;      # Plymouth animation + quiet boot
{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  cfg = config.local.boot;
in
{
  imports = [ inputs.lanzaboote.nixosModules.lanzaboote ];

  options.local.boot = {
    secureBoot = lib.mkEnableOption "Secure Boot via Lanzaboote (auto-generates and enrolls keys)";
    splash = lib.mkEnableOption "the NixQuick Plymouth boot animation";
  };

  config = lib.mkMerge [
    {
      boot.loader.efi.canTouchEfiVariables = lib.mkDefault true;
      # Lanzaboote replaces systemd-boot, so only one is on.
      boot.loader.systemd-boot.enable = lib.mkDefault (!cfg.secureBoot);
    }

    (lib.mkIf cfg.secureBoot {
      environment.systemPackages = [ pkgs.sbctl ];
      boot.lanzaboote = {
        enable = true;
        pkiBundle = "/var/lib/sbctl";
        autoGenerateKeys.enable = true;
        autoEnrollKeys = {
          enable = true;
          autoReboot = true;
        };
      };
    })

    (lib.mkIf cfg.splash {
      boot.kernelParams = [ "quiet" "splash" "loglevel=3" "rd.udev.log_level=3" ];
      boot.plymouth = {
        enable = true;
        theme = "bootTheme";
        themePackages = [ (pkgs.callPackage ../packages/bootTheme/package.nix { }) ];
      };
      stylix.targets.plymouth.enable = false;
    })
  ];
}
