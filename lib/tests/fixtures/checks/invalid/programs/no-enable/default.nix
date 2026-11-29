{ lib, ... }:
{
  options.programs.no-enable.value = lib.mkOption {
    type = lib.types.str;
    default = "";
    description = "Example value.";
  };
}
