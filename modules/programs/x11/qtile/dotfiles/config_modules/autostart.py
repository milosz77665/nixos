import shutil
from libqtile import hook
import os
import subprocess

from .variables import WALLPAPER_METADATA_PATH, MONITOR_CONFIG_PATH
from .utils.touchpad import configure_touchpad


def _wallpaper_path():
    try:
        with open(WALLPAPER_METADATA_PATH, "r", encoding="utf-8") as f:
            path = f.read().rstrip("\r\n")
    except OSError:
        return None
    if not path or not os.path.isfile(path):
        return None
    return path


@hook.subscribe.startup_once
def autostart():
    # Configure Monitors
    if os.path.exists(MONITOR_CONFIG_PATH):
        subprocess.call([MONITOR_CONFIG_PATH])

    # Touchpad configuration
    configure_touchpad()

    # Picom
    # if os.environ.get("XDG_SESSION_TYPE") != "wayland":
    #     subprocess.Popen(["picom", "--backend", "glx", "--vsync", "-b"])

    # Udiskie automount
    # if shutil.which("udiskie"):
    #     subprocess.Popen(["udiskie", "-t", "-a"])

    # Gnome keyring
    # subprocess.Popen(
    #     ["/usr/bin/gnome-keyring-daemon", "--start", "--components=secrets,ssh"]
    # )

    # Policy kit
    # if shutil.which("lxpolkit"):
    #     subprocess.Popen(["lxpolkit"])

    # Wallpaper
    wallpaper = _wallpaper_path()
    if wallpaper:
        subprocess.Popen(["betterlockscreen", "-u", wallpaper])
        if os.environ.get("XDG_SESSION_TYPE") == "wayland":
            subprocess.Popen(["swaybg", "-i", wallpaper])
        else:
            subprocess.Popen(["feh", "--bg-fill", wallpaper])

    # Screensaver
    # subprocess.Popen(["xscreensaver", "-no-splash"])
