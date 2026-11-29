{ lib, ... }:
{
  options.programs.dev.opencode = {
    enable = lib.mkEnableOption "OpenCode (terminal AI coding agent)";
  };
}
