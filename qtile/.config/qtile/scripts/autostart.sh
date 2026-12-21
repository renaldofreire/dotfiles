#!/bin/sh
export XDG_CURRENT_DESKTOP=Qtile EDITOR=nvim VISUAL=nvim
dbus-update-activation-environment --systemd DISPLAY XAUTHORITY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE
systemctl --user start --no-block xdg-desktop-portal-gtk.service xdg-desktop-portal.service
start_once() {
    command -v "$1" >/dev/null || return 0
    pgrep -u "$(id -u)" -x "$1" >/dev/null || "$@" &
}
start_once lxpolkit
start_once picom
start_once nm-applet --sm-disable --indicator
start_once dunst
if [ -x "$HOME/.fehbg" ]; then
    "$HOME/.fehbg" &
elif command -v nitrogen >/dev/null && [ -f "$HOME/.config/nitrogen/bg-saved.cfg" ]; then
    nitrogen --restore &
fi
xset r rate 300 50
xset s noblank
(sleep 3 && alacritty) &
if command -v zen-browser >/dev/null; then (sleep 4 && zen-browser) & fi
if [ -x "$HOME/.joplin/Joplin.AppImage" ]; then (sleep 5 && "$HOME/.joplin/Joplin.AppImage") & fi
if command -v strawberry >/dev/null; then (sleep 6 && strawberry) & fi
if command -v dropbox >/dev/null; then (sleep 7 && dropbox start) & fi
