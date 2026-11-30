{
  lib,
  config,
  ...
}:
let
  cfg = config.programs.ai.ollama;
in
{
  config = lib.mkIf cfg.enable {
    home.packages = [ cfg.package ];
  };
}
