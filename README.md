# NixQuick

A plain NixOS flake: NixOS 26.05 stable, COSMIC desktop, Home Manager. No frameworks.

## Layout

```
flake.nix                               inputs + the one machine
hosts/desktop/configuration.nix         system: boot, desktop, user, nix settings
hosts/desktop/home.nix                  your apps and dotfiles (Home Manager)
hosts/desktop/hardware-configuration.nix  disks/hardware (generated per machine)
```

That's the whole flow: `flake.nix` → `configuration.nix` → `home.nix`.

## First use

```sh
git clone -b <this-branch> https://github.com/Zenko64/NixQuick.git ~/nixos
cd ~/nixos

# 1. Use your real hardware config
cp /etc/nixos/hardware-configuration.nix hosts/desktop/

# 2. Edit hostname, username, timezone in configuration.nix and git name/email in home.nix

# 3. Apply
sudo nixos-rebuild switch --flake .#desktop
```

> `system.stateVersion` is set to `26.05`. If your current install was made with
> an older release, set it to the value in your existing `/etc/nixos/configuration.nix`.

## Everyday

| Want to…                | Do this                                              |
|-------------------------|------------------------------------------------------|
| Add a system package    | `environment.systemPackages` in `configuration.nix`  |
| Add a user app          | `home.packages` in `home.nix`                        |
| Apply changes           | `sudo nixos-rebuild switch --flake .#desktop`        |
| Update packages         | `nix flake update` then rebuild                      |
| Roll back               | pick an older entry at boot, or `sudo nixos-rebuild switch --rollback` |

Adding a second machine: copy `hosts/desktop` to `hosts/<name>` and add another
entry under `nixosConfigurations` in `flake.nix`.
