{ lib }:
{
  pkgs,
  name,
  palette,
  template,
  target,
}:
let
  colorNames = map (index: "color${toString index}") (lib.range 0 15);

  replacements = {
    inherit (palette) background foreground cursor;
  }
  // lib.genAttrs colorNames (colorName: palette.${colorName});

  render =
    rendered: marker: builtins.replaceStrings [ "{${marker}}" ] [ replacements.${marker} ] rendered;

  file = pkgs.writeText name (lib.foldl' render template (builtins.attrNames replacements));

  activation = (import ./mkMutableFileActivation.nix { inherit lib; }) {
    source = file;
    target = target;
  };
in
{
  inherit file target activation;
}
