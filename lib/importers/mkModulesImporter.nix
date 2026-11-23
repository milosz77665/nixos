{ target, basePath }:
{ lib, localLib, ... }@args:
let
  # Two-level importer: collects files from `basePath` itself and from each
  # subdirectory (e.g. `programs/<category>/<program>`). Compare `mkImporter`,
  # which only reads the flat level.
  shallowPaths =
    (localLib.importers.mkImporter {
      targets = [
        "default"
        target
      ];
      inherit basePath;
    } args).imports;

  subDirectories = localLib.utils.getDirectories { path = basePath; };
  deepPaths = lib.concatMap (
    subDirectory:
    (localLib.importers.mkImporter {
      targets = [
        "default"
        target
      ];
      basePath = basePath + "/${subDirectory}";
    } args).imports
  ) subDirectories;
in
{
  imports = shallowPaths ++ deepPaths;
}
