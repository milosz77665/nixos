{ target, basePath }:
{ lib, localLib, ... }:
let
  modules = localLib.utils.getModuleDirectories { inherit basePath; };

  moduleImports =
    module:
    lib.concatMap
      (
        name:
        let
          path = module.path + "/${name}.nix";
        in
        lib.optional (builtins.pathExists path) path
      )
      [
        "default"
        target
      ];
in
{
  imports = lib.concatMap moduleImports modules;
}
