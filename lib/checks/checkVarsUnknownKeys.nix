{ lib, localLib }:

# Returns warnings for keys in committed vars files that are not part of the
# vars schema. Unknown keys are silently ignored, so a typo can hide a missing
# setting.
{ basePath, paths }:
let
  knownPaths = localLib.utils.varsSchemaPaths.knownPaths;

  checkFile =
    path:
    builtins.map (key: "${path}: unknown key ${key}") (
      localLib.utils.getUnknownVarsKeys {
        vars = import (basePath + "/${path}");
        inherit knownPaths;
      }
    );
in
lib.concatMap checkFile paths
