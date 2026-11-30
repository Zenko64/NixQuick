# COSMIC desktop.
{ config, lib, ... }:
{
  options.local.desktop.cosmic.enable = lib.mkEnableOption "the COSMIC desktop";

  config = lib.mkIf config.local.desktop.cosmic.enable {
    services.desktopManager.cosmic.enable = true;
  };
}
