# Home Manager config for "user": apps, dotfiles, personal keybinds.
{ lib, pkgs, ... }:
{
  home.packages = with pkgs; [
    nautilus
    spotify
    discord
    vscode
    claude-code
    btop
  ];

  # Wallpapers end up in ~/.wallpapers (Caelestia's picker reads from here).
  home.file.".wallpapers".source = ./wallpapers;

  programs = {
    fish = {
      enable = true;
      plugins = [
        {
          name = "tide";
          src = pkgs.fishPlugins.tide.src;
        }
      ];
    };
    kitty.enable = true;
    direnv.enable = true;
    neovim.enable = true;
    fastfetch.enable = true;

    git = {
      enable = true;
      settings.user = {
        name = "Your Name";
        email = "you@example.com";
      };
    };
  };

  # Personal Hyprland keybinds (ignored when Hyprland is off).
  wayland.windowManager.hyprland.settings.bind = [
    "SUPER, T, exec, ${lib.getExe pkgs.kitty}"
    "SUPER, E, exec, ${lib.getExe pkgs.nautilus}"
  ];
}
