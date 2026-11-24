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

  varsFixtures = [
    ../../hosts/vars.example.nix
    ../../hosts/test/vars.nix
    ../../hosts/test/home/vars.nix
    ../../hosts/test/mac/vars.nix
    ../../hosts/test/droid/vars.nix
  ];

  checkVarsFile =
    path:
    let
      errors = localLib.utils.checkVarsSchema { vars = import path; };
    in
    builtins.map (error: "${toString path}: ${error}") errors;

  varsErrors = lib.concatMap checkVarsFile varsFixtures;

  varsMessage =
    if varsErrors == [ ] then
      "ok\n"
    else
      throw ''
        Invalid vars files:
        ${lib.concatMapStringsSep "\n" (error: "  - ${error}") varsErrors}
      '';
in
builtins.listToAttrs [
  {
    name = "structure-layout";
    value = pkgs.writeText "structure-layout" layoutMessage;
  }
  {
    name = "structure-vars-example";
    value = pkgs.writeText "structure-vars-example" varsMessage;
  }
]
