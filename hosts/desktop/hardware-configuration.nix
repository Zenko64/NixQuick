# PLACEHOLDER — replace this file with your machine's real one:
#   sudo nixos-generate-config --show-hardware-config > hosts/desktop/hardware-configuration.nix
# (or copy /etc/nixos/hardware-configuration.nix from your current install)
{ ... }:
{
  fileSystems."/" = {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
  };
  fileSystems."/boot" = {
    device = "/dev/disk/by-label/boot";
    fsType = "vfat";
  };
}
