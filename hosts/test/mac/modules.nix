{
  core.host.display = "none";
  programs = {
    ai.llama-cpp.enable = true;
    ai.ollama.enable = true;
    cli-tools.atuin.enable = true;
    cli-tools.lazydocker.enable = true;
    cli-tools.lazygit.enable = true;
    cli-tools.starship.enable = true;
    cli-tools.yazi.enable = true;
    cli-tools.zellij.enable = true;
    dev.dbeaver.enable = true;
    dev.direnv.enable = true;
    dev.git.enable = true;
    dev.hunk.enable = true;
    dev.neovim.enable = true;
    dev.go.enable = true;
    dev.nodejs.enable = true;
    dev.opencode.enable = true;
    media.ffmpeg.enable = true;
    network.openvpn.enable = true;
    shells.bash.enable = true;
    terminals.alacritty.enable = true;
  };

  theme = {
    fonts.enable = true;
  };
}
