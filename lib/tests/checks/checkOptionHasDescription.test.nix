{ lib, localLib }:
let
  check =
    basePath:
    localLib.checks.checkOptionHasDescription { inherit lib localLib; } {
      inherit basePath;
      roots = [ "programs" ];
    };
in
{
  "test checks.checkOptionHasDescription: accepts documented options" = {
    expr = check ../fixtures/checks/valid;
    expected = [ ];
  };

  "test checks.checkOptionHasDescription: reports blank, missing and empty enable descriptions" = {
    expr = check ../fixtures/checks/invalid;
    expected = [
      "programs-descriptions: programs.descriptions.blank has no description"
      "programs-descriptions: programs.descriptions.enable has empty enable option text"
      "programs-descriptions: programs.descriptions.missing has no description"
    ];
  };
}
