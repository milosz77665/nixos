{
  lib,
  pkgs,
  ...
}:
{
  options.programs.ai.llama-cpp = {
    enable = lib.mkEnableOption "llama.cpp (local language model inference tools)";
    package = lib.mkPackageOption pkgs "llama-cpp" { };
  };
}
