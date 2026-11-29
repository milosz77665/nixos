{ lib, localLib }:
let
  check =
    basePath:
    localLib.checks.checkModuleIsolation
      {
        inherit lib localLib;
        pkgs = { };
        pkgsUnstable = { };
        pkgsQtile = { };
        vars = { };
      }
      {
        inherit basePath;
        roots = [ "programs" ];
      };
in
{
  "test checks.checkModuleIsolation: accepts own project options and native integration" = {
    expr = check ../fixtures/checks/valid;
    expected = [ ];
  };

  "test checks.checkModuleIsolation: reports foreign options in defaults, helpers and each target" = {
    expr = check ../fixtures/checks/isolation;
    expected = [
      "programs-from-default: default.nix sets programs.other.enable outside programs.from-default"
      "programs-from-helper: settings.nix sets programs.other.enable outside programs.from-helper"
      "programs-from-target: home.nix sets programs.other.enable outside programs.from-target"
      "programs-from-target: system.nix sets programs.other.enable outside programs.from-target"
      "programs-from-target: droid.nix sets programs.other.enable outside programs.from-target"
    ];
  };
}
