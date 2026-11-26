{
  basePath,
  pkgs,
  roots,
}:
{ lib, localLib, ... }:
let
  pathToString = path: lib.concatStringsSep "." path;

  orphanFiles = localLib.utils.getOrphanModuleFiles { inherit basePath roots; };

  layoutMessage =
    if orphanFiles == [ ] then
      "ok\n"
    else
      throw ''
        Found module files outside a module directory or not imported by it:
        ${lib.concatMapStringsSep "\n" (file: "  - ${pathToString file}") orphanFiles}
      '';

in
builtins.listToAttrs [
  {
    name = "structure-layout";
    value = pkgs.writeText "structure-layout" layoutMessage;
  }
]
