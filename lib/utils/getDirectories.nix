{ lib }:
{ path }:
if builtins.pathExists path then
  lib.attrNames (lib.filterAttrs (_: type: type == "directory") (builtins.readDir path))
else
  [ ]
