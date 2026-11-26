{ lib }:

# Returns the dotted paths of keys in `vars` that are not part of `knownPaths`.
# Reports the first unknown key on each branch and does not descend into it.
{ vars, knownPaths }:
let
  pathToString = path: lib.concatStringsSep "." path;

  isPrefixOfKnownPath = path: lib.any (knownPath: lib.lists.hasPrefix path knownPath) knownPaths;

  walk =
    path: value:
    if lib.elem path knownPaths then
      [ ]
    else if isPrefixOfKnownPath path then
      lib.optionals (builtins.isAttrs value) (
        lib.concatMap (name: walk (path ++ [ name ]) value.${name}) (builtins.attrNames value)
      )
    else
      [ (pathToString path) ];
in
walk [ ] vars
