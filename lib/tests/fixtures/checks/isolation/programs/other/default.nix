{ lib, ... }:
{
  options.programs.other.enable = lib.mkEnableOption "the other program";
}
