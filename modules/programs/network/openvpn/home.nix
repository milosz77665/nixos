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
    home.packages = [ pkgs.openvpn ];
  };
}
