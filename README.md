<div align="center">
  <img src="_assets/logo.svg" width="128" alt="NixQuick Logo">
  <h1>NixQuick</h1>
  <p><i>Simple multi-host NixOS config. NixOS 26.05 stable.</i></p>
</div>

## How it fits together

```
flake.nix            lists your machines (mkHost "name" "system")
hosts/<name>/        one folder per machine: turn features on with `local.*`
homes/<user>/        Home Manager per user: apps, dotfiles, keybinds
modules/             the features (all plain NixOS modules)
  core.nix             nix settings, firewall, Home Manager
  boot.nix             systemd-boot, Secure Boot, boot splash
  server.nix           hardened server defaults
  desktop/
    default.nix        audio, network, fonts (on when any desktop is on)
    cosmic.nix         COSMIC
    hyprland/          Hyprland + caelestia or ashell shell
    greeter.nix        login screen
    theme.nix          Stylix theming
    themes.nix         the theme list
packages/bootTheme/  Plymouth boot animation
```

Flow: `flake.nix` → `hosts/<name>` → `modules/` (switched on by `local.*` options) → `homes/<user>`.

## Options

```nix
local = {
  desktop = {
    cosmic.enable = true;
    hyprland.enable = true;          # both can be on, pick at login
    hyprland.shell = "caelestia";    # "caelestia" | "ashell" | null
    greeter = "cosmic";              # "cosmic" | "tuigreet" | "regreet"
    theme = "catppuccin-mocha";      # any name in modules/desktop/themes.nix
    wallpaper = ./wall.png;          # optional, overrides the theme's image
  };
  boot.splash = true;
  boot.secureBoot = true;            # Lanzaboote, enrolls keys automatically
  server.enable = true;
  server.trustedIPs = [ "192.168.0.0/24" ];
};
```

## Themes

`catppuccin-mocha` `catppuccin-macchiato` `catppuccin-frappe` `catppuccin-latte`
`tokyo-night-dark` `tokyo-night-storm` `tokyo-night-moon` `tokyo-night-light`
`gruvbox-dark`

Add one by adding an entry to `modules/desktop/themes.nix`.

## First use

```sh
git clone -b <this-branch> https://github.com/Zenko64/NixQuick.git ~/nixos && cd ~/nixos
cp /etc/nixos/hardware-configuration.nix hosts/desktop/
# edit hosts/desktop/default.nix (user, timezone) and homes/user/home.nix (git name/email)
sudo nixos-rebuild switch --flake .#desktop
```

`system.stateVersion` is `26.05`. If your install is older, use the value from your old
`/etc/nixos/configuration.nix`.

## Everyday

| Want to…              | Do this                                           |
|-----------------------|---------------------------------------------------|
| Add a machine         | `hosts/<name>/default.nix` + one line in `flake.nix` |
| Add a user app        | `home.packages` in `homes/<user>/home.nix`        |
| Add a system package  | `environment.systemPackages` in the host file     |
| Apply                 | `sudo nixos-rebuild switch --flake .#<name>`      |
| Update                | `nix flake update`, then apply                    |
| Roll back             | older boot entry, or `sudo nixos-rebuild switch --rollback` |
