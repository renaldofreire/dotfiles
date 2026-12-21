#!/bin/sh
export XDG_CURRENT_DESKTOP=Qtile EDITOR=nvim VISUAL=nvim
dbus-update-activation-environment --systemd DISPLAY XAUTHORITY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE
systemctl --user start --no-block xdg-desktop-portal-gtk.service xdg-desktop-portal.service
start_once() {
    command -v "$1" >/dev/null || return 0
    pgrep -u "$(id -u)" -x "$1" >/dev/null || "$@" &
}
if ! pgrep -u "$(id -u)" -f '^/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1( |$)' >/dev/null; then
    /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1 &
fi
gnome-keyring-daemon --start >/dev/null
start_once picom --config "$HOME/.config/qtile/scripts/picom.conf"
start_once nm-applet --sm-disable --indicator
start_once wired
# Restore the saved image before Variety resumes its rotation schedule.
if [ -x "$HOME/.local/bin/variety-current" ]; then
    wallpaper=$("$HOME/.local/bin/variety-current")
    if [ -f "$wallpaper" ]; then
        feh --no-fehbg --bg-fill "$wallpaper"
    fi
fi
start_once variety
xset r rate 300 50
xfce4-screensaver &
xfce4-power-manager &
(sleep 3 && alacritty) &
if command -v zen-browser >/dev/null; then (sleep 4 && zen-browser) & fi
if [ -x "$HOME/.joplin/Joplin.AppImage" ]; then (sleep 5 && "$HOME/.joplin/Joplin.AppImage") & fi
if command -v feishin >/dev/null; then (sleep 6 && feishin) & fi
if command -v dropbox >/dev/null; then (sleep 7 && dropbox start) & fi
