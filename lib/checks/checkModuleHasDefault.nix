{ lib, localLib }:

# Returns the relative paths of directories that contain Nix files but no
# `default.nix`. Such directories look like modules, yet importers silently
# skip them.
{ basePath, roots }:
let
  containsNixFile =
    path: lib.any (name: lib.hasSuffix ".nix" name) (builtins.attrNames (builtins.readDir path));

  discover =
    directory:
    lib.concatMap (
      name:
      let
        path = directory + "/${name}";
      in
      if builtins.pathExists (path + "/default.nix") then
        [ ]
      else if containsNixFile path then
        [ path ]
      else
        discover path
    ) (lib.filter (name: name != "dotfiles") (localLib.utils.getDirectories { path = directory; }));

  relativePath = path: lib.removePrefix "${toString basePath}/" (toString path);
in
builtins.map relativePath (lib.concatMap (root: discover (basePath + "/${root}")) roots)
