{
  hostName,
  lib,
  customVarsPath ? null,
  requiredPaths ? (import ../utils/varsSchemaPaths.nix).commonRequiredPaths,
  requireSystemStateVersion ? false,
}:
let
  varsPath = if customVarsPath != null then customVarsPath else ../../hosts/${hostName}/vars.nix;

  hint =
    if customVarsPath != null then
      "The configured customVarsPath does not exist."
    else
      "Copy hosts/vars.example.nix to hosts/${hostName}/vars.nix and fill it in.";

  vars = import varsPath;

  schemaProblems = (import ../utils/checkVarsSchema.nix { inherit lib; }) {
    inherit vars requiredPaths requireSystemStateVersion;
  };

  formatProblems = lib.concatMapStringsSep "\n" (problem: "  - ${problem}");
in
if !(builtins.pathExists varsPath) then
  throw ''
    Missing vars file for host "${hostName}": ${toString varsPath}
    ${hint}
    Local builds must use path:$PWD#${hostName} so Nix sees untracked files.
  ''
else if schemaProblems != [ ] then
  throw ''
    Invalid vars for host "${hostName}": ${toString varsPath}

    ${formatProblems schemaProblems}
  ''
else
  vars
