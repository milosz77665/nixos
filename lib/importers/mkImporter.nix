# Flat importer: reads `<target>.nix` files directly below `basePath` (one
# level). Use `mkModulesImporter` for recursively discovered project modules.
{
  targets,
  basePath,
}:
{ lib, localLib, ... }:
let
  directories = localLib.utils.getDirectories { path = basePath; };

  collectFiles =
    directory:
    lib.concatMap (
      target:
      let
        targetPath = basePath + "/${directory}/${target}.nix";
      in
      lib.optional (builtins.pathExists targetPath) targetPath
    ) targets;
in
{
  imports = lib.concatMap collectFiles directories;
}
