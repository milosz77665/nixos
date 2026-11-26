{ lib, localLib }:

# Returns schema problems for committed vars files, labelled with the file path
# relative to `basePath`. Each file states whether its hosts require
# `systemStateVersion`.
{ basePath, files }:
let
  checkFile =
    { path, requireSystemStateVersion }:
    let
      problems = localLib.utils.checkVarsSchema {
        vars = import (basePath + "/${path}");
        inherit requireSystemStateVersion;
      };
    in
    builtins.map (problem: "${path}: ${problem}") problems;
in
lib.concatMap checkFile files
