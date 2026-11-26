{ lib, localLib }:

# Returns problems for hosts that contain the same package name in multiple
# versions (different derivation paths).
{ hosts }:
let
  checkScope =
    hostName: scope: packages:
    let
      duplicates = localLib.utils.getDuplicatePackages packages;
      describe =
        packageName: drvPaths:
        "${hostName} (${scope}): ${packageName} in multiple versions: ${lib.concatStringsSep ", " drvPaths}";
    in
    lib.mapAttrsToList describe duplicates;

  checkHost = hostName: scopes: lib.concatLists (lib.mapAttrsToList (checkScope hostName) scopes);
in
lib.concatLists (lib.mapAttrsToList checkHost hosts)
