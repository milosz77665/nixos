{ lib }:
packages:
let
  derivations = builtins.filter lib.isDerivation packages;

  # Group by pname, otherwise different versions land in separate groups.
  byPackage = lib.groupBy lib.getName derivations;

  drvPaths = entries: lib.unique (map (package: package.drvPath) entries);

  conflicting = lib.filterAttrs (_: entries: builtins.length (drvPaths entries) > 1) byPackage;
in
lib.mapAttrs (_: drvPaths) conflicting
