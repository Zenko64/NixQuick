# System configuration for the "desktop" machine.
{ pkgs, ... }:
{
  imports = [ ./hardware-configuration.nix ];

  # ----- Boot -----
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # ----- Machine -----
  networking.hostName = "desktop";
  networking.networkmanager.enable = true;
  time.timeZone = "America/New_York";
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "us";
  zramSwap.enable = true;

  # ----- Desktop: COSMIC -----
  services.desktopManager.cosmic.enable = true;
  services.displayManager.cosmic-greeter.enable = true;

  # Sound
  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  # Bluetooth
  hardware.bluetooth.enable = true;

  # Fonts
  fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];

  # ----- NVIDIA (uncomment if you have an NVIDIA card) -----
  # services.xserver.videoDrivers = [ "nvidia" ];
  # hardware.graphics.enable = true;
  # hardware.nvidia = {
  #   open = true;
  #   powerManagement.enable = true;
  # };

  # ----- User (rename "user" here AND in home-manager.users below) -----
  users.users.user = {
    isNormalUser = true;
    initialPassword = "password"; # change with `passwd` after first login
    extraGroups = [ "wheel" "networkmanager" "video" "audio" ];
    shell = pkgs.fish;
  };
  programs.fish.enable = true;

  # Per-user apps and dotfiles live in home.nix
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    users.user = ./home.nix;
  };

  # ----- System programs -----
  programs.firefox.enable = true;
  environment.systemPackages = with pkgs; [
    git
    vim
    wget
  ];

  # ----- Nix -----
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
  };
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  nixpkgs.config.allowUnfree = true;

  # Set once at install time. Don't change it when upgrading NixOS.
  system.stateVersion = "26.05";
}
