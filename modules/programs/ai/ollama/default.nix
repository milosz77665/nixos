{
  lib,
  pkgs,
  ...
}:
{
  options.programs.ai.ollama = {
    enable = lib.mkEnableOption "Ollama (local language models and NixOS server)";
    package = lib.mkPackageOption pkgs "ollama" { };
  };
}
