# Home Manager: apps and dotfiles for "user".
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    vscode
    discord
    spotify
    btop
  ];

  programs.fish.enable = true;
  programs.direnv.enable = true;

  programs.git = {
    enable = true;
    settings.user = {
      name = "Your Name";
      email = "you@example.com";
    };
  };

  # Keep equal to system.stateVersion in configuration.nix.
  home.stateVersion = "26.05";
}
