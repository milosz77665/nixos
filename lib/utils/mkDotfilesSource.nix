{ lib, projectRoot }:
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

  repoPath = vars.repoPath or null;
  validRepoPath = builtins.isString repoPath && lib.hasPrefix "/" repoPath;
in
if mode == "store" then
  source
else if mode == "live" then
  if relativePath == null then
    throw "mkDotfilesSource: source ${sourceString} is outside the project root ${projectRootString}"
  else if !validRepoPath then
    throw "mkDotfilesSource: vars.repoPath must be an absolute path for live dotfiles"
  else
    config.lib.file.mkOutOfStoreSymlink (
      if relativePath == "" then repoPath else "${repoPath}/${relativePath}"
    )
else
  throw "mkDotfilesSource: unknown dotfiles mode ${toString mode}"
