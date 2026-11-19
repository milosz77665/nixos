{ ... }:
{
  profiles.wayland.enable = true;

  desktop.xdg.enable = true;

  programs = {
    cli-tools.atuin.enable = true;
    cli-tools.lazydocker.enable = true;
    cli-tools.lazygit.enable = true;
    cli-tools.starship.enable = true;
    cli-tools.yazi.enable = true;
    cli-tools.zellij.enable = true;
    dev.neovim.enable = true;
    file-managers.nemo.enable = true;
    network.network-manager.enable = true;
    shells.bash.enable = true;
    terminals.ghostty.enable = true;
  };

  theme = {
    cursors.enable = true;
    fonts.enable = true;
    gtk.enable = true;
    icons.enable = true;
    palette = {
      enable = true;
      variant = "blueberry-banana";
    };
    wallpapers.enable = true;
  };
}
