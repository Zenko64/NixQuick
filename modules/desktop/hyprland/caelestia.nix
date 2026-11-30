# Caelestia shell for Hyprland (Home Manager).
# Bar, launcher (SUPER+R), notifications, wallpaper picker (~/.wallpapers).
{ lib, pkgs, config, inputs, ... }:
{
  imports = [ inputs.caelestia-shell.homeManagerModules.default ];

  home.packages = [ pkgs.wl-clipboard pkgs.cliphist ];

  # Started by Hyprland (not systemd) so they never run inside other desktops.
  services.hyprpolkitagent.enable = true;
  systemd.user.services.hyprpolkitagent = lib.mkForce { };

  wayland.windowManager.hyprland.settings = {
    general.gaps_out = lib.mkForce "5 5 5 5";
    bind = [ "$mainMod, R, exec, caelestia shell drawers toggle launcher" ];
    exec-once = [
      "uwsm app -- caelestia shell -d"
      "uwsm app -- ${pkgs.hyprpolkitagent}/libexec/hyprpolkitagent"
      "uwsm app -- wl-paste --watch cliphist store"
    ];
  };

  programs.caelestia = {
    enable = true;
    systemd.enable = false;
    cli = {
      enable = true;
      settings.theme.enableGtk = false;
    };
    settings = {
      border.rounding = 15;
      dashboard.showOnHover = false;
      appearance.transparency = {
        enabled = true;
        base = 0.75;
        layers = 0.75;
      };
      general.apps = {
        terminal = [ (lib.getExe pkgs.kitty) ];
        audio = [ (lib.getExe pkgs.pwvucontrol) ];
        playback = [ (lib.getExe pkgs.mpv) ];
        explorer = [ "${lib.getExe pkgs.nautilus} --new-window" ];
      };
      services = {
        useFahrenheit = false;
        useTwelveHourClock = true;
      };
      utilities.toasts = {
        chargingChanged = false;
        capsLockChanged = false;
        numLockChanged = false;
      };
      paths.wallpaperDir = "${config.home.homeDirectory}/.wallpapers";
    };
  };
}
