{ vars, ... }:
{
  hardware = {
    audio.enable = true;
    battery.enable = true;
    bt.enable = true;
    network.enable = true;
    storage.ntfs.enable = true;
  };

  core.display-server = "wayland";
  desktop.xdg.enable = true;
  programs = {
    audio.pavucontrol.enable = true;
    battery.acpi.enable = true;
    browsers.brave.enable = true;
    browsers.chrome.enable = true;
    browsers.firefox.enable = true;
    cli-tools.atuin.enable = true;
    cli-tools.lazydocker.enable = true;
    cli-tools.lazygit.enable = true;
    cli-tools.starship.enable = true;
    cli-tools.yazi.enable = true;
    cli-tools.zellij.enable = true;
    communicators.discord.enable = true;
    dev.direnv.enable = true;
    dev.drawio.enable = true;
    dev.git.enable = true;
    dev.neovim.enable = true;
    dev.postman.enable = true;
    dev.vscode.enable = true;
    dev.go.enable = true;
    dev.nodejs.enable = true;
    dev.docker.enable = true;
    dev.virtualbox.enable = true;
    dev.wireshark.enable = true;
    disk.baobab.enable = true;
    disk.gnome-disk-utility.enable = true;
    disk.udiskie.enable = true;
    disk.disk-utils.enable = true;
    desktop.sddm.enable = true;
    file-managers.nautilus.enable = true;
    file-managers.nemo.enable = true;
    file-managers.thunar.enable = true;
    gaming.heroic.enable = true;
    gaming.lutris.enable = true;
    gaming.wine.enable = true;
    gaming.steam.enable = true;
    graphics.gimp.enable = true;
    media.ffmpeg.enable = true;
    media.imv.enable = true;
    media.mpv.enable = true;
    music.spotify.enable = true;
    network.network-manager.enable = true;
    network.qbittorrent.enable = true;
    notes.gnome-text-editor.enable = true;
    notes.obsidian.enable = true;
    notifications.dunst.enable = true;
    office.evince.enable = true;
    office.libreoffice.enable = true;
    office.okular.enable = true;
    office.zathura.enable = true;
    printing.hp.enable = true;
    security.polkit-gnome.enable = true;
    security.seahorse.enable = true;
    security.secrets.enable = true;
    shells.bash.enable = true;
    system-utils.gnome-system-monitor.enable = true;
    system-utils.timeshift.enable = true;
    terminals.alacritty.enable = true;
    terminals.ghostty.enable = true;
    tools.flameshot.enable = true;
    tools.qalculate.enable = true;
    wm-wayland.fuzzel.enable = true;
    wm-wayland.niri.enable = true;
    wm-wayland.ozone-fix.enable = true;
    wm-wayland.swaybg.enable = true;
    wm-wayland.swaylock.enable = true;
    wm-wayland.swaync.enable = true;
    wm-wayland.waybar.enable = true;
    wm-wayland.wdisplays.enable = true;
    wm-wayland.wl-clipboard.enable = true;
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
