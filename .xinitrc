#!/bin/sh

# X11 xinitrc.d scripts (default)
if [ -d /etc/X11/xinit/xinitrc.d ]; then
    for f in /etc/X11/xinit/xinitrc.d/?*.sh; do
        [ -x "$f" ] && . "$f"
    done
    unset f
fi

# Pass the full environment (PATH etc.) to systemd/D-Bus activated programs (eg. portals)
dbus-update-activation-environment --systemd --all

# User programs
exec i3
