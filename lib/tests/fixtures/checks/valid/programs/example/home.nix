{ lib, config, ... }:
{
  config = lib.mkIf config.programs.example.enable {
    programs.example.label = "enabled";
    home.sessionVariables.EXAMPLE_LABEL = config.programs.example.label;
  };
}
