{ lib, localLib }:
let
  palette = {
    background = "#112233";
    foreground = "#ddeeff";
    cursor = "#abcdef";
  }
  // lib.genAttrs (map (index: "color${toString index}") (lib.range 0 15)) (_: "#445566");

  arguments = {
    inherit palette;
    pkgs.writeText = name: _: "/generated/${name}";
    name = "colors.css";
    template = "{background} {foreground} {cursor} {color0} {color15}";
    target = "/home/test/Nix Config/colors.css";
  };

  colors = localLib.utils.mkPaletteFile arguments;
in
{
  "test utils.mkPaletteFile: renders special and ANSI colors" = {
    expr = (localLib.utils.mkPaletteFile (arguments // { pkgs.writeText = _: text: text; })).file;
    expected = "#112233 #ddeeff #abcdef #445566 #445566";
  };

  "test utils.mkPaletteFile: writes after checks and before file linking" = {
    expr = {
      inherit (colors.activation) after before;
    };
    expected = {
      after = [ "writeBoundary" ];
      before = [ "linkGeneration" ];
    };
  };

  "test utils.mkPaletteFile: preserves shell quoting in the activation entry" = {
    expr = colors.activation.data;
    expected = ''
      run mkdir -p '/home/test/Nix Config'
      run rm -f '/home/test/Nix Config/colors.css'
      run install -m 0644 /generated/colors.css '/home/test/Nix Config/colors.css'
    '';
  };
}
