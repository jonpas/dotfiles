#!/bin/bash

# Set monitor configuration (initially)
. ~/.config/i3/monitor.sh

if [ "$HOSTNAME" = "loki" ]; then
    # Set monitor configuration again, delayed to ensure refresh rate gets set correctly
    sleep 3 && . ~/.config/i3/monitor.sh &

    # Load OpenRGB profile
    ~/dotfiles/rgb/rgb.sh on
fi

# Lock on ACPI events (suspend / hibernate / screen blank)
xss-lock --transfer-sleep-lock -- ~/.config/i3/lock.sh &

# Let programs inhibit the screensaver (video, calls) via org.freedesktop.ScreenSaver
# Not on odin, where light-locker owns that D-Bus name (needed by lock.sh)
if [ "$HOSTNAME" = "loki" ]; then
    ~/dotfiles/lib/inhibit.py &
fi

# Prepare workspaces
if [ "$HOSTNAME" = "loki" ]; then
    i3-msg "workspace 0 ; append_layout ~/.config/i3/workspace-0.json"
    i3-msg "workspace 1 ; append_layout ~/.config/i3/workspace-1.json"
    i3-msg "workspace 2 ; append_layout ~/.config/i3/workspace-2.json"
elif [ "$HOSTNAME" = "odin" ]; then
    i3-msg "workspace 1 ; append_layout ~/.config/i3/workspace-1-odin.json"
fi

# Auto-start programs
i3-sensible-terminal --title "Terminal: htop" htop &
i3-sensible-terminal --title 'Terminal: VM' &
dunst & # notifications
lxpolkit & # PolicyKit authentication agent
udiskie -s & # USB automounter
kdeconnect-indicator &
bitwarden-desktop &

if [ "$HOSTNAME" = "loki" ]; then
    firefox &

    i3-sensible-terminal --title "Terminal: sensors" watch -t "sensors zenpower-pci-00c3 -A | grep °C" &
    discord &
    slack &
    chromium &
    #signal-desktop &
    sleep 1 && firefox --new-window about:logo & # allow main firefox to start and take over its window first, as that window will eat whichever comes first

    # Background
    evolution &
elif [ "$HOSTNAME" = "odin" ]; then
    light-locker &

    i3-sensible-terminal --title "Terminal: sensors" watch -t "sensors coretemp-isa-0000 -A | grep °C" &
    i3-sensible-terminal &
fi
