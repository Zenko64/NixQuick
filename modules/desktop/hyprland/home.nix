# Hyprland user config (Home Manager).
{ config, lib, pkgs, ... }:
{
  home.packages = with pkgs; [
    pwvucontrol # audio mixer
    nwg-displays # monitor layout GUI, writes monitors.conf
    libnotify
    playerctl
  ];

  # nwg-displays writes these; create them empty so Hyprland doesn't error.
  systemd.user.tmpfiles.rules = [
    "f ${config.xdg.configHome}/hypr/monitors.conf 0644 - - -"
    "f ${config.xdg.configHome}/hypr/workspaces.conf 0644 - - -"
  ];

  # Give UWSM the Home Manager session variables.
  xdg.configFile."uwsm/env".source =
    "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh";

  home.pointerCursor.hyprcursor.enable = true;

  wayland.windowManager.hyprland = {
    enable = true;
    systemd.enable = false; # UWSM handles the session
    package = null; # use the system package and portal
    portalPackage = null;

    settings = import ./settings.nix { inherit config lib pkgs; };

    extraConfig = ''
      windowrule {
          name = suppress-maximize-events
          match:class = .*
          suppress_event = maximize
      }
      windowrule {
          name = fix-xwayland-drags
          match:class = ^$
          match:title = ^$
          match:xwayland = true
          match:float = true
          match:fullscreen = false
          match:pin = false
          no_focus = true
      }
    '';
  };
}
