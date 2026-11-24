{ lib, localLib }:

# Returns module files that no standard integration file imports. Importers
# silently ignore such files, so they are effectively dead.
{ basePath, roots }:
let
  pathToString = path: lib.concatStringsSep "." path;

  orphanFiles = localLib.utils.getOrphanModuleFiles { inherit basePath roots; };
in
builtins.map pathToString orphanFiles
