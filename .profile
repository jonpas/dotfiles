# Login environment, inherited by the X session, terminals and portal-launched programs
# Read by .bash_profile (startx, tty, SSH) and display managers (LightDM)

export TERMINAL=kitty
export EDITOR=nvim
export FZF_DEFAULT_COMMAND='fd --hidden --follow --exclude ".git"' # use with fd instead of find

# Disable dotnet telemetry
export DOTNET_CLI_TELEMETRY_OPTOUT=1

if [ -z "$SSH_CONNECTION" ] && [ -S "$HOME/.bitwarden-ssh-agent.sock" ]; then
    export SSH_AUTH_SOCK="$HOME/.bitwarden-ssh-agent.sock"
fi

# PATH is already exported, appending keeps it exported
[ -d "$HOME/.cargo/bin" ] && PATH="$PATH:$HOME/.cargo/bin"
PATH="$PATH:$HOME/.local/bin"
