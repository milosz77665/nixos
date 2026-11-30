{
  lib,
  ...
}:
{
  options.programs.network.openvpn = {
    enable = lib.mkEnableOption "OpenVPN (VPN client and NixOS NetworkManager integration)";
  };
}
