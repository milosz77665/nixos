{ lib, ... }:
{
  options.programs.string-enable.enable = lib.mkOption {
    type = lib.types.str;
    default = "";
    description = "An incorrectly typed enable option.";
  };
}
