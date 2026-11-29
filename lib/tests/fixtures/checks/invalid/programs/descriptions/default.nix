{ lib, ... }:
{
  options.programs.descriptions = {
    enable = lib.mkEnableOption "";
    blank = lib.mkOption {
      type = lib.types.str;
      default = "";
      description = " \n ";
    };
    missing = lib.mkOption {
      type = lib.types.str;
      default = "";
    };
  };
}
