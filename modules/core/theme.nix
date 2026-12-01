{ lib, pkgs, ... }:
{
  theme.palette.enable = lib.mkDefault true;
  theme.font.enable = lib.mkDefault true;
  theme.icons.enable = lib.mkDefault pkgs.stdenv.isLinux;
}
