{ lib }:
# Returns the names of direct subdirectories of `path`; [] if it is missing.
{ path }:
if builtins.pathExists path then
  lib.attrNames (lib.filterAttrs (_: type: type == "directory") (builtins.readDir path))
else
  [ ]
