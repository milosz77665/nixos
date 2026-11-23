{ target, basePath }:
{ lib, localLib, ... }@args:
let
  # Modules sit two levels deep (e.g. programs/<category>/<program>), so collect
  # files from basePath itself and from each of its subdirectories.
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
