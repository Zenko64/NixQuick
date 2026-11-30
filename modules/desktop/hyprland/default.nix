# Hyprland, launched through UWSM, with a choice of desktop shell (bar, launcher, etc).
#
#   local.desktop.hyprland.enable = true;
#   local.desktop.hyprland.shell = "caelestia";   # or "ashell", or null for bare Hyprland
#
# Keybinds and looks live in settings.nix. Add your own per user with
# `wayland.windowManager.hyprland.settings` in their home.nix.
{ config, lib, pkgs, ... }:
let
  cfg = config.local.desktop.hyprland;
in
{
  options.local.desktop.hyprland = {
    enable = lib.mkEnableOption "Hyprland";
    shell = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum [ "caelestia" "ashell" ]);
      default = "caelestia";
      description = "Desktop shell running on top of Hyprland.";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.uwsm.enable = true;
    programs.hyprland = {
      enable = true;
      withUWSM = true;

      # Show a single "Hyprland" login entry that starts through UWSM + start-hyprland.
      package = pkgs.hyprland.overrideAttrs (prev: {
        postInstall = (prev.postInstall or "") + ''
          rm $out/share/wayland-sessions/hyprland.desktop
          substituteInPlace $out/share/wayland-sessions/hyprland-uwsm.desktop \
            --replace-fail "Name=Hyprland (uwsm-managed)" "Name=Hyprland" \
            --replace-fail "start -e -D Hyprland hyprland.desktop" \
                           "start -e -D Hyprland -- $out/bin/start-hyprland"
        '';
        passthru.providedSessions = [ "hyprland-uwsm" ];
      });
    };

    services.libinput.enable = true;
    environment.systemPackages = [ pkgs.brightnessctl ];

    # Per-user Hyprland config, applied to every home on this host.
    home-manager.sharedModules = [
      ./home.nix
    ]
    ++ lib.optional (cfg.shell == "caelestia") ./caelestia.nix
    ++ lib.optional (cfg.shell == "ashell") ./ashell.nix;
  };
}
