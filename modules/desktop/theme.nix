# Theming with Stylix. Applies to the system and every user's home.
#
#   local.desktop.theme = "catppuccin-mocha";   # any name from themes.nix
#   local.desktop.wallpaper = ./my-wallpaper.png;
{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  cfg = config.local.desktop;
  themes = import ./themes.nix;
  theme = themes.${cfg.theme};
in
{
  imports = [ inputs.stylix.nixosModules.stylix ];

  options.local.desktop = {
    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum (lib.attrNames themes));
      default = null;
      description = "Theme name from themes.nix. null = no theming.";
    };
    wallpaper = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = "Wallpaper. Falls back to the theme's own image.";
    };
  };

  config = lib.mkIf (cfg.theme != null) {
    stylix = {
      enable = true;
      polarity = theme.polarity;
      base16Scheme = "${pkgs.base16-schemes}/share/themes/${theme.scheme}.yaml";
      image = if cfg.wallpaper != null then cfg.wallpaper else theme.image or null;

      opacity = {
        applications = 0.85;
        desktop = 0.875;
        popups = 0.9;
        terminal = 0.85;
      };
      cursor = {
        package = pkgs.nordzy-cursor-theme;
        name = theme.cursor;
        size = 24;
      };
      icons = {
        enable = true;
        package = pkgs.nordzy-icon-theme;
        dark = "Nordzy-cyan-dark";
        light = "Nordzy-cyan";
      };
    };
  };
}
