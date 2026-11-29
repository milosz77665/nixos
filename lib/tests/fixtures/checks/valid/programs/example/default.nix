{ lib, ... }:
{
  options.programs.example = {
    enable = lib.mkEnableOption "the example program";
    label = lib.mkOption {
      type = lib.types.str;
      default = "base";
      description = "Example label.";
    };
  };
  config.programs.example.label = lib.mkDefault "local";
}
