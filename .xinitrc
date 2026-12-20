#!/bin/sh

# X11 xinitrc.d scripts (default)
if [ -d /etc/X11/xinit/xinitrc.d ]; then
    for f in /etc/X11/xinit/xinitrc.d/?*.sh; do
        [ -x "$f" ] && . "$f"
    done
    unset f
fi

# X11 resources (cursor size), before i3 so i3bar picks them up (display managers do this themselves)
xrdb -merge ~/.Xresources

# Pass the full environment (PATH etc.) to systemd/D-Bus activated programs (eg. portals)
dbus-update-activation-environment --systemd --all

# User programs
exec i3
