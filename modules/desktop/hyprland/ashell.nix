# ashell bar for Hyprland (Home Manager), plus the pieces it needs:
# walker launcher (SUPER+R), hyprpaper wallpaper, hyprlock (SUPER+SHIFT+L), hypridle.
{ lib, pkgs, ... }:
let
  weatherCity = "New York";
in
{
  # These run from Hyprland (not systemd) so they never start inside other desktops.
  services.hyprpaper.enable = true;
  services.hypridle.enable = true;
  services.hyprpolkitagent.enable = true;
  services.elephant.enable = true;
  services.walker = {
    enable = true;
    enableElephantIntegration = true;
  };
  systemd.user.services = {
    hyprpaper = lib.mkForce { };
    hypridle = lib.mkForce { };
    hyprpolkitagent = lib.mkForce { };
    elephant = lib.mkForce { };
    walker = lib.mkForce { };
  };

  wayland.windowManager.hyprland.settings = {
    general.gaps_out = lib.mkForce "15 15 0 15";
    bind = [
      "$mainMod, R, exec, ${lib.getExe pkgs.walker}"
      "$mainMod $altMod, L, exec, hyprlock"
    ];
    exec-once = [
      "uwsm app -- ashell"
      "uwsm app -- ${lib.getExe pkgs.hyprpaper}"
      "uwsm app -- ${lib.getExe pkgs.hypridle}"
      "uwsm app -- ${pkgs.hyprpolkitagent}/libexec/hyprpolkitagent"
      "uwsm app -- ${lib.getExe pkgs.elephant}"
      "uwsm app -- ${lib.getExe pkgs.walker} --gapplication-service"
    ];
    layerrule = [
      "blur on, match:namespace ashell-main-layer"
      "blur on, match:namespace ashell-menu-layer"
      "ignore_alpha 0.5, match:namespace ashell-main-layer"
      "ignore_alpha 0.5, match:namespace ashell-menu-layer"
    ];
  };

  # Lock screen: blurred screenshot.
  stylix.targets.hyprlock.image.enable = false;
  programs.hyprlock = {
    enable = true;
    settings = {
      general = {
        hide_cursor = true;
        ignore_empty_input = true;
      };
      background = {
        path = "screenshot";
        blur_passes = 4;
        blur_size = 8;
      };
    };
  };

  # Idle: dim at 2.5 min, lock at ~4 min, screen off at 5 min.
  # (Don't turn the screen off before locking; it can leave you on a black screen.)
  services.hypridle.settings = {
    general = {
      before_sleep_cmd = "hyprlock";
      after_sleep_cmd = "hyprctl dispatch dpms on";
    };
    listener = [
      {
        timeout = 150;
        on-timeout = "brightnessctl -s set 50%";
        on-resume = "brightnessctl -r";
      }
      {
        timeout = 225;
        on-timeout = "brightnessctl -s set 10%; hyprlock";
        on-resume = "brightnessctl -r";
      }
      {
        timeout = 300;
        on-timeout = "hyprctl dispatch dpms off";
        on-resume = "hyprctl dispatch dpms on";
      }
    ];
  };

  programs.ashell = {
    enable = true;
    settings = {
      log_level = "warn";
      position = "Top";
      modules = {
        left = [ "appLauncher" "Workspaces" ];
        center = [ "WindowTitle" ];
        right = [
          "MediaPlayer"
          "Tray"
          [ "SystemInfo" "Tempo" "Notifications" "Privacy" "Settings" ]
        ];
      };
      CustomModule = [
        {
          name = "appLauncher";
          icon = " 󰀶  ";
          command = "walker";
        }
      ];
      workspaces = {
        visibility_mode = "All";
        enable_workspace_filling = true;
      };
      system_info.indicators = [ "Memory" "Temperature" ];
      window_title.truncate_title_after_length = 64;
      media_player.truncate_title_after_length = 64;
      tempo = {
        clock_format = "%a %d - %R";
        weather_location.City = weatherCity;
        weather_indicator = "IconAndTemperature";
      };
      notifications = {
        grouped = true;
        toast = true;
        toast_position = "top_right";
        toast_timeout = 4000;
        blocklist = [ "blueman" "^org\\.gnome\\." ];
      };
      settings = {
        lock_cmd = "playerctl --all-players pause; hyprlock &";
        audio_sinks_more_cmd = "pwvucontrol -t 3";
        audio_sources_more_cmd = "pwvucontrol -t 4";
        wifi_more_cmd = "nm-connection-editor";
        vpn_more_cmd = "nm-connection-editor";
        bluetooth_more_cmd = "blueman-manager";
        indicators = [ "IdleInhibitor" "PowerProfile" "Vpn" "Network" "Audio" "Battery" ];
      };
      appearance = {
        scale_factor = 1.12;
        style = "Islands";
      };
    };
  };
}
