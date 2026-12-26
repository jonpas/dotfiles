# Environment is set in .profile at login
# Non-interactive shells stop here
[[ $- != *i* ]] && return

source /usr/share/blesh/ble.sh --attach=none
eval "$(starship init bash)"

# Prevent overwriting files with > (use >| to force)
set -o noclobber

# History (based on bash-sensible, ble.sh handles completion, key bindings and saving each line)
shopt -s histappend # append to the history file, don't overwrite it
shopt -s cmdhist    # save multi-line commands as one entry
HISTSIZE=1000000    # huge, but not too huge due to erasedups
HISTFILESIZE=1000000
HISTCONTROL="erasedups:ignoreboth"              # no duplicates, no lines starting with a space
HISTIGNORE="&:[ ]*:exit:ls:bg:fg:history:clear" # don't record trivial commands
HISTTIMEFORMAT='%F %T '                         # ISO 8601 timestamps

# vi-mode
set -o vi

# Bind fg for switching between vim and terminal (C-z / C-a)
bind -x '"\C-a":"fg"'

alias sudo='sudo ' # check 2nd word for alias as well

alias ls='ls --color=auto'
alias dir='dir --color=auto'
alias vdir='vdir --color=auto'

alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'

alias ll='ls -alhFv --color=auto --group-directories-first'
alias la='ls -Av'
alias l='ls -CFv'

alias fd='fd --hidden'
alias bc='bc -lq'

alias vim='nvim'
alias lg='lazygit'
alias sshc='TERM=vt100 \ssh' # kitty terminfo is different, use vt100 for SSH for maximum compatibility
alias ssh='kitten ssh'       # makes use of TERM=xterm-kitty and automatically copies terminfo files
alias rsyncnoperm="rsync -azPZ"

alias cleandisk='yay -Sc && paccache -rk1 && sudo trash-empty --all-users'

alias sysinfo='echo "" && fastfetch'
alias weather='curl http://wttr.in/Lenart'
alias vm='sudo ~/dotfiles/vm/win-pci.sh'

alias vcam="sudo modprobe v4l2loopback exclusive_caps=1 card_label='OBS Virtual Camera'"
alias vcamrm="sudo modprobe -r v4l2loopback"

alias matlab='matlab -desktop -nosplash -useStartupFolderPref'

function set_win_title() {
    echo -ne "\033]2;$TERMINAL: $(pwd) \007"
}
starship_precmd_user_func="set_win_title"

function setname() {
    i3-msg title_format "$@"
}
function setnamep() {
    i3-msg focus parent, title_format "$@", focus child
}

function yay() {
    command yay "$@" && pkill -RTMIN+4 i3status-rs
}

function gpu() {
    DRI_PRIME=1 "$@" # PRIME
}
alias obs='vk_pro obs'

function vnc() {
    display=2 # default 1080p display
    if [ ! -z "$1" ]; then
        display=$1
    fi

    displays=(
        3440x1440+0+795
        2560x1080+3440+1080
        1920x1080+3440+0)
    echo "Starting x11vnc with -clip ${displays[display]}"
    x11vnc -display :0 -localhost -clip ${displays[display]}
}

function unlock-keyring() {
    read -rsp "Password: " pass
    export $(echo -n "$pass" | gnome-keyring-daemon --replace --unlock)
    unset pass
}

if [ -f /usr/share/bash-completion/completions/git ]; then
    source /usr/share/bash-completion/completions/git
fi

if [ -f /usr/share/bash-completion/completions/gh ]; then
    source /usr/share/bash-completion/completions/gh
fi

if [ -f /usr/share/nvm/init-nvm.sh ]; then
    # init-vm.sh is slow, only init on request
    alias nvminit='. /usr/share/nvm/init-nvm.sh'
fi

if [ -f /usr/share/fzf-marks/fzf-marks.bash ]; then
    source /usr/share/fzf-marks/fzf-marks.bash
fi

if [ "$HOSTNAME" = "odin" ]; then
    alias vm='sudo ~/dotfiles/vm/win-gvt.sh'
fi

eval "$(zoxide init bash)"
[[ ${BLE_VERSION-} ]] && ble-attach
