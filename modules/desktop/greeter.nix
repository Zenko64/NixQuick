# Login screen.
#
#   local.desktop.greeter = "cosmic";    # default when COSMIC is on
#   local.desktop.greeter = "tuigreet";  # default otherwise
#   local.desktop.greeter = "regreet";
{ config, lib, pkgs, ... }:
let
  cfg = config.local.desktop;
  sessions = config.services.displayManager.sessionData.desktops;
in
{
  options.local.desktop.greeter = lib.mkOption {
    type = lib.types.enum [ "cosmic" "tuigreet" "regreet" ];
    default = if cfg.cosmic.enable then "cosmic" else "tuigreet";
    description = "Which login screen to use.";
  };

  config = lib.mkIf cfg.enable (lib.mkMerge [
    (lib.mkIf (cfg.greeter == "cosmic") {
      services.displayManager.cosmic-greeter.enable = true;
    })

    (lib.mkIf (cfg.greeter == "tuigreet") {
      services.greetd = {
        enable = true;
        settings.default_session = {
          user = "greeter";
          command = lib.concatStringsSep " " [
            (lib.getExe pkgs.tuigreet)
            "--time --remember --remember-session"
            "--sessions ${sessions}/share/wayland-sessions:${sessions}/share/xsessions"
          ];
        };
      };
    })

    (lib.mkIf (cfg.greeter == "regreet") {
      services.greetd.enable = true;
      programs.regreet.enable = true;
    })
  ]);
}
