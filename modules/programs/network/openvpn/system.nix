{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.programs.network.openvpn;
in
{
  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ pkgs.openvpn ];
    networking.networkmanager.plugins = [ pkgs.networkmanager-openvpn ];
  };
}
