# Desktop machine.
{ pkgs, ... }:
{
  imports = [ ./hardware-configuration.nix ];

  # ----- NixQuick options -----
  local = {
    desktop = {
      cosmic.enable = true;
      # hyprland.enable = true;        # both can be on, pick at login
      # hyprland.shell = "ashell";     # default is "caelestia"
      theme = "catppuccin-mocha";      # see modules/desktop/themes.nix
      # greeter = "tuigreet";          # default: "cosmic" when COSMIC is on
    };
    boot.splash = true;
    # boot.secureBoot = true;
  };

  boot.kernelPackages = pkgs.linuxPackages_latest;

  # ----- Locale -----
  time.timeZone = "America/New_York";
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "us";

  # ----- NVIDIA (uncomment if you have one) -----
  # services.xserver.videoDrivers = [ "nvidia" ];
  # hardware.graphics = { enable = true; enable32Bit = true; };
  # hardware.nvidia = { open = true; powerManagement.enable = true; };

  # ----- Users -----
  users.users.user = {
    isNormalUser = true;
    initialPassword = "password"; # change with `passwd` after first login
    extraGroups = [ "wheel" "networkmanager" "video" "audio" "input" ];
    shell = pkgs.fish;
  };
  home-manager.users.user = ../../homes/user/home.nix;

  # ----- System programs -----
  programs.fish.enable = true;
  programs.firefox.enable = true;
  # programs.steam.enable = true;
  environment.systemPackages = with pkgs; [ git vim wget ];

  # Set once at install time. Don't change it when upgrading NixOS.
  system.stateVersion = "26.05";
}
