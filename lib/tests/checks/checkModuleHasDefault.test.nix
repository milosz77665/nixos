{ lib, localLib }:
let
  check =
    basePath:
    localLib.checks.checkModuleHasDefault { inherit lib localLib; } {
      inherit basePath;
      roots = [ "programs" ];
    };
in
{
  "test checks.checkModuleHasDefault: accepts module directories" = {
    expr = check ../fixtures/checks/valid;
    expected = [ ];
  };

  "test checks.checkModuleHasDefault: reports integration files without default.nix" = {
    expr = check ../fixtures/checks/invalid;
    expected = [ "programs/no-default" ];
  };
}
