{ lib, projectRoot }:
let
  schemaPaths = import ./varsSchemaPaths.nix;
  checkVarsSchema = import ./checkVarsSchema.nix { inherit lib; };
in
{
  config,
  vars,
  source,
  mode ? config.core.dotfiles.mode,
}:
let
  projectRootString = lib.removeSuffix "/" (toString projectRoot);
  sourceString = toString source;

  relativePath =
    if sourceString == projectRootString then
      ""
    else if lib.hasPrefix (projectRootString + "/") sourceString then
      lib.removePrefix (projectRootString + "/") sourceString
    else
      null;

  liveProblems = checkVarsSchema {
    inherit vars;
    requiredPaths = schemaPaths.liveDotfilesRequiredPaths;
  };

  formatProblems = lib.concatMapStringsSep "\n" (problem: "  - ${problem}");
in
if mode == "store" then
  source
else if mode == "live" then
  if relativePath == null then
    throw "mkDotfilesSource: source ${sourceString} is outside the project root ${projectRootString}"
  else if liveProblems != [ ] then
    throw ''
      mkDotfilesSource: invalid vars for live dotfiles:

      ${formatProblems liveProblems}
    ''
  else
    config.lib.file.mkOutOfStoreSymlink (
      if relativePath == "" then vars.repoPath else "${vars.repoPath}/${relativePath}"
    )
else
  throw "mkDotfilesSource: unknown dotfiles mode ${toString mode}"
