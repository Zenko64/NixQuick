# Hardened server defaults: SSH keys only, fail2ban, AppArmor, disk health.
#
#   local.server.enable = true;
#   local.server.trustedIPs = [ "192.168.0.0/24" ];  # never banned by fail2ban
{ config, lib, ... }:
let
  cfg = config.local.server;
in
{
  options.local.server = {
    enable = lib.mkEnableOption "hardened server defaults";
    trustedIPs = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "IPs/ranges fail2ban will never ban.";
    };
  };

  config = lib.mkIf cfg.enable {
    networking.useNetworkd = true;

    services.openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "prohibit-password";
        AllowGroups = [ "users" ];
        X11Forwarding = false;
      };
    };
    programs.mosh.enable = true;

    services.fail2ban = {
      enable = true;
      maxretry = 6;
      bantime = "30m";
      ignoreIP = [ "127.0.0.1/8" "::1/128" ] ++ cfg.trustedIPs;
    };

    security.apparmor.enable = true;
    security.auditd.enable = true;

    services.fwupd.enable = true;
    services.smartd.enable = true;
    services.fstrim.enable = true;
    services.btrfs.autoScrub = lib.mkIf (config.fileSystems."/".fsType == "btrfs") {
      enable = true;
      fileSystems = [ "/" ];
    };
  };
}
