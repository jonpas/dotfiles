dotfiles
========

Dotfiles for Arch Linux with i3, nvim, rofi, kitty... and VFIO.

## Setup

```sh
$ git config core.hooksPath .githooks

```

- Editor: [LazyVim](https://www.lazyvim.org/) with automatic plugin installation.
- File Manager: [Yazi](https://yazi-rs.github.io/) with `yazi/install.sh`.
- Custom programs: `lib/`

## Config Locations

```sh
~/ && /root/
    - .Xresources
    - .bashrc
    - .bash_profile
    - .profile
    - .blerc*
    - .drirc (GPU)
    - .gtkrc-2.0
    - .popt
    - .tmux.conf (REMOTE)
    - .urlview
    - .xinitrc (~VFIO)
    - .xprofile
~/.config/
    - dunst*
    - gsimplecal*
    - gtk-3.0/*
    - gtk-4.0/*
    - i3* (~VFIO)
    - kitty*
    - lazygit*
    - nvim*
    - networkmanager-dmenu*
    - rgb/profiles* (~/.config/OpenRGB/profiles)
    - rofi*
    - starship.toml*
    - udiskie*
    - xdg-desktop-portal*
    - xdg-desktop-portal-termfilechooser*
    - yay*
    - yazi*
~/.local/
    - share/applications/* (proxsign is copied to /usr/share/applications/)
/boot/
    - loader! _(systemd-boot)_
/etc/
    - NetworkManager/dispatcher.d/*
    - X11/* (VFIO)
    - X11/xorg.conf.d/*
    - bluetooth/* (copied due to permissions)
    - bumblebee/* (GPU)
    - default/*(-hostname) (~VFIO)
    - dhcpcd/* (SRV)
    - docker/*(-hostname)
    - lightdm/* (copied due to permissions)
    - modprobe.d/* (~VFIO)
    - nut(-hostname)/! (UPS) _(all permissions `root:root` or `root:nut`)_
        - sudoers.d/! -> /etc/sudoers.d/ _(use `sudo visudo -f /etc/sudoers.d/*`)_
        - systemd/! -> /etc/systemd/system/
    - samba/*(-hostname) (~VFIO/SRV)
    - sane.d/*
    - security/*
    - ssh/*(-hostname)
    - udev/rules.d/* (~VFIO)
    - ufw/applications.d/*
    - fonts/*
    - fstab(-hostname)
    - looking-glass-client.ini (VFIO)
    - mkinitcpio.conf (VFIO)
    - sysctl.d/*(-hostname) (SRV)
None
    - backup (BAK)
    - lib
    - vm (VFIO)
```
_Notes:_
- _`*` folder symlinked, `/*` all files in folder symlinked, `!` copied (sensitive or boot information)._
- _`(-hostname)` for splitting different files for different machines._
- _`(BAK)` for backup tools._
- _`(VFIO)` for PCI passthrough Virtual Machine setup (`~` for partially VFIO)._
- _`(GPU)` for GPUs._
- _`(REMOTE)` for remote machine work._
- _`(SRV)` for server._
- _`(UPS)` for uninterruptible power supply._

## Printing

### Canon Pixma MX475

Arch packages:
- `cups`
- `cups-bjnp` (Canon USB over IP protocol driver)
- `gutenprint` (best driver for Pixma printers)
