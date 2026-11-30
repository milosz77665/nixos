{
  lib,
  config,
  ...
}:
let
  cfg = config.programs.ai.llama-cpp;
in
{
  config = lib.mkIf cfg.enable {
    home.packages = [ cfg.package ];
  };
}
