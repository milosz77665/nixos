{ pkgs, ... }:
{
  profiles.dev.enable = true;

  programs = {
    cli-tools.zellij.enable = true;
    cli-tools.starship.enable = true;
    dev.direnv.enable = true;
    dev.go.enable = true;
    dev.nodejs.enable = true;
  };

  theme = {
    font = {
      monospace.name = "Office Code Pro";
      monospace.package = pkgs.office-code-pro;
      monospace.file = "${pkgs.office-code-pro}/share/fonts/opentype/OfficeCodePro-Regular.otf";
    };
    nix-on-droid-theme.enable = true;
  };
}
