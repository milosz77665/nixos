{ lib, ... }:
{
  options.programs.other.enable = lib.mkEnableOption "another program";
}
