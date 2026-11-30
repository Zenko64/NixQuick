# Every module is imported on every host.
# Nothing happens until a host turns it on through a `local.*` option.
{
  imports = [
    ./core.nix
    ./boot.nix
    ./server.nix
    ./desktop
  ];
}
