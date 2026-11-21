import shutil
from libqtile import hook
import os
import subprocess

from .variables import DEFAULT_WALLPAPER_PATH, MONITOR_CONFIG_PATH
from .utils.touchpad import configure_touchpad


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
    if os.path.exists(DEFAULT_WALLPAPER_PATH):
        subprocess.Popen(["betterlockscreen", "-u", DEFAULT_WALLPAPER_PATH])
        if os.environ.get("XDG_SESSION_TYPE") == "wayland":
            subprocess.Popen(["swaybg", "-i", DEFAULT_WALLPAPER_PATH])
        else:
            subprocess.Popen(["feh", "--bg-fill", DEFAULT_WALLPAPER_PATH])

    # Screensaver
    # subprocess.Popen(["xscreensaver", "-no-splash"])
