{ lib, pkgs, ... }:
{
  theme.palette.enable = lib.mkDefault true;
  theme.fonts.enable = lib.mkDefault true;
  theme.icons.enable = lib.mkDefault pkgs.stdenv.isLinux;
}
