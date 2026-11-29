{ lib, localLib }:
let
  check =
    basePath:
    localLib.checks.checkOptionPathMatchesDirectory { inherit lib localLib; } {
      inherit basePath;
      roots = [ "programs" ];
    };
in
{
  "test checks.checkOptionPathMatchesDirectory: accepts matching options and a boolean enable" = {
    expr = check ../fixtures/checks/valid;
    expected = [ ];
  };

  "test checks.checkOptionPathMatchesDirectory: reports foreign paths and missing or non-boolean enable" =
    {
      expr = check ../fixtures/checks/invalid;
      expected = [
        "programs-no-enable: missing programs.no-enable.enable"
        "programs-string-enable: programs.string-enable.enable is not a bool option"
        "programs-wrong-path: programs.other.enable is outside programs.wrong-path"
        "programs-wrong-path: missing programs.wrong-path.enable"
      ];
    };
}
