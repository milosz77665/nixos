{ lib }:
let
  getFilePaths = import ./getFilePaths.nix { inherit lib; };
in
# Returns orphaned files as lists of path segments relative to `basePath`
# (the same shape as `getFilePaths`).
{
  basePath,
  roots,
  standardFiles ? [
    "default.nix"
    "home.nix"
    "system.nix"
    "droid.nix"
  ],
}:
let
  nixFiles = builtins.filter (file: lib.hasSuffix ".nix" (lib.last file)) (getFilePaths {
    inherit basePath roots;
    ignoredDirectories = [ "dotfiles" ];
  });

  filePath = segments: basePath + ("/" + lib.concatStringsSep "/" segments);
  fileName = file: lib.last file;
  fileDirectory = file: lib.init file;

  # Match path tokens instead of raw substrings so imports work with or without
  # the .nix suffix and do not collide with longer file names.
  isPathToken =
    token: builtins.isString token && (lib.hasPrefix "." token || lib.hasPrefix "/" token);
  pathStem = token: lib.removeSuffix ".nix" (lib.last (lib.splitString "/" token));
  referencedStems =
    content: map pathStem (builtins.filter isPathToken (builtins.split "[^A-Za-z0-9_./-]+" content));

  isReferenced =
    file:
    let
      directory = filePath (fileDirectory file);
      stem = pathStem (fileName file);
    in
    lib.any (
      candidate:
      builtins.pathExists (directory + "/${candidate}")
      && lib.elem stem (referencedStems (builtins.readFile (directory + "/${candidate}")))
    ) standardFiles;
in
builtins.filter (
  file:
  let
    directory = filePath (fileDirectory file);
    name = fileName file;
    hasDefault = builtins.pathExists (directory + "/default.nix");
  in
  if !hasDefault then
    true
  else if lib.elem name standardFiles then
    false
  else
    !(isReferenced file)
) nixFiles
