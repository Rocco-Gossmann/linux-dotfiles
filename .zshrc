# WARN: this Init-file allows ZSH to automatically start any command by
# by writing it into the ZSH_AUTOLAUNCH Env-Var.
# If you are concerend about this, go to the end of this file and remove
# the last IF block

ZSH_DISABLE_COMPFIX=
#if [[ "$OSTYPE" != darwin* ]]; then
#
	autoload -Uz compinit
	compinit

# BM: ZSH / Terminal config
#==============================================================================
HISTFILE=~/.zshhistory
HISTSIZE=1000
SAVEHIST=1000

setopt notify
unsetopt beep
bindkey -v

# BM: Own env-Vars
#==============================================================================
export GOPRIVATE=github.com/rocco-gossmann
export DOTNET_CLI_UI_LANGUAGE=en
# export TERM=xterm-256color
export VISUAL=nvim
export EDITOR=nvim
[ -e "$HOME/dotnet" ] && export DOTNET_ROOT=$HOME/dotnet
export DOTNET_CLI_TELEMETRY_OPTOUT=1

# Usefull Aliasses
#==============================================================================

alias edit=$VISUAL
alias disk=yazi

# alias help="f(){ bash -c \"help \$@\" }; f"
alias -g NoErr="2>/dev/null"
alias -g NoOut="1>/dev/null"
alias -g Silent="1>/dev/null 2>/dev/null"

# open markdown in nvim, when file called directly
alias -s md="nvim"

alias ls='ls -G'
alias ll='ls -Glh'
alias la='ls -Galh'
alias dir='ls -Galh'

alias hascmd="f(){ which \$@ 1> /dev/null && echo \"yep\" || echo \"nope\"}; f"
alias myfg="f(){ jobs | grep -e \$@ | xargs | sed -r 's/^\[([0-9]+)\].*$/\1/' ; unset -f f; }; f"
alias fg="ju(){ fg %\`myfg \$@\`; unset -f ju; }; ju"
alias tailf="tf(){ tail -f \$@ | sed -e \"s#\\\\\\\\n#\\n#g\"; unset -f tf }; tf"
alias ta="[[ \"$TMUX\" = \"\" ]] && tmux -u attach || tmux choose-tree"

alias du="du -chd1 2>/dev/null | sort -h -k 1,1"

alias unsloth-start="nohup unsloth studio run --silent --host 0.0.0.0 --api-only \
  --parallel 4 \
  --model unsloth/Qwen4-35B-A3B-GGUF:UD-IQ2_XXS \
  --context-length 92000 > /tmp/unsloth_studio.log 2>&1 &
"
alias unsloth-stop="unsloth studio stop"

alias lg=lazygit
alias ldoc=lazydocker
alias vim=nvim
alias vi=nvim
alias pm=passmenu
alias tm="tmux-workspace \"main\""
alias db="nvim -c DBUI"
alias mr="make run"
alias doc="docker compose"
alias prettyjson="jq --color-output | less -FR"


# BM: Shortcut tweeks
#==============================================================================
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^ e' edit-command-line # edit current command in $VISUAL
bindkey ' ' magic-space # expand historic commands
bindkey '^ ' menu-complete

function clear-current-shell { zle clear-screen; }
zle -N clear-current-shell
bindkey '^ c' clear-current-shell

# BM: inject envvars to ssh
#==============================================================================
alias orig_ssh=`which ssh`
alias ssh="TERM=xterm-256color orig_ssh"

# BM: small commands to fix varous things, that break on Mac sometimes
#==============================================================================
alias fix-alttab="killall AltTab && open /Applications/AltTab.app"
alias fix-gpg="gpgconf --kill gpg-agent && gpgconf --launch gpg-agent"
alias fix-mac-autoupdate="defaults write com.apple.SoftwareUpdate UserNotificationDate -date \"2090-02-07 23:22:47 +0000\"; defaults write com.apple.SoftwareUpdate MajorOSUserNotificationDate -date \"2090-02-07 23:22:47 +0000\""
alias fix-openvpn="sudo launchctl load /Library/LaunchDaemons/org.openvpn.client.plist"
alias fix-cleansysdiagnosis="sudo rm /private/var/tmp/sysdiagnose*.tar.gz"


# BM: extend $PATH
#==============================================================================
export PATH="/opt/homebrew/opt/openjdk@25/bin:$PATH"
[ -e "/usr/local/go/bin" ] && export PATH="/usr/local/go/bin:$PATH"
[ -e "/opt/homebrew/bin" ] && export PATH="/opt/homebrew/bin:$PATH"
[ -e "/opt/homebrew/sbin" ] && export PATH="/opt/homebrew/sbin:$PATH"
[ -e "/opt/homebrew/bin" ] && export PATH="/opt/homebrew/bin:$PATH"

[ -e "/Applications/Docker.app/Contents/Resources/bin" ] && export PATH="/Applications/Docker.app/Contents/Resources/bin:$PATH"


[ -e "$HOME/bin" ] && export PATH="$HOME/bin:$PATH"
[ -e "$HOME/dotnet" ] && export PATH="$HOME/dotnet:$PATH"
[ -e "$HOME/.local/bin" ] && export PATH="$HOME/.local/bin:$PATH"
[ -e "$HOME/.deno/bin" ] && export PATH="$HOME/.deno/bin:$PATH"
[ -e "$HOME/go/bin" ] && export PATH="$HOME/go/bin:$PATH"
[ -e "$HOME/.local/share/nvim/mason/bin" ] && export PATH="$HOME/.local/share/nvim/mason/bin:$PATH"



# BM: source a bunch of stuff from homebrew and fixing homebrew permission
#==============================================================================
[ "$HOMEBREW_PREFIX" = "" ] && [ "`hascmd brew`" = "yep" ] && export HOMEBREW_PREFIX=$(brew --prefix)

export HBP=$HOMEBREW_PREFIX
[[ `hascmd brew` == "yep" ]] && ( [[ `stat $HBP | awk '{print $5}'` == `whoami` ]] || sudo chown -R `whoami` /opt/homebrew /usr/local/Homebrew )

[ -f $HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ] && source $HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
[ -f $HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh ] && source $HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh


# BM: activate autocompletion for apps, that don't activate by default
#==============================================================================
[ "`hascmd docker`" = "yep" ] && source <(docker completion zsh 2>/dev/null)
[ "`hascmd tnt`" = "yep" ] && source <(tnt completion zsh 2>/dev/null)
[ "`hascmd gowas`" = "yep" ] && source <(gowas completion zsh 2>/dev/null)
[ "`hascmd zoxide`" = "yep" ] && source <(zoxide init zsh 2>/dev/null) && eval "$(zoxide init --cmd cd zsh)"
[ "`hascmd jj`" = "yep" ] && source <(jj util completion zsh 2>/dev/null) && eval "$(zoxide init --cmd cd zsh)"

[ -f "$HOME/.deno/env" ] && source  "$HOME/.deno/env"
[ -f "$HOME/.fzf.zsh" ] && source "$HOME/.fzf.zsh"


# BM: Tweaks
#==============================================================================
# [[ "$TERM_PROGRAM" == "vscode" ]] && . "$(code --locate-shell-integration-path zsh)"

if [ "$TERM_PROGRAM" != "Apple_Terminal" ]; then
  [ "`hascmd oh-my-posh`" = "yep" ] && source <(oh-my-posh init zsh --config $HOME/.config/oh-my-posh/omp.toml)
fi

# BM: ZSH - Autolaunch
# -----------------------------------------------------------------------------
# Launching bash commands via Env-Var
#==============================================================================
if [ "$ZSH_AUTOLAUNCH" != "" ]; then
	cmd="$ZSH_AUTOLAUNCH"
	unset ZSH_AUTOLAUNCH
	bash -i -c $cmd
fi

# Added by LM Studio CLI (lms)
export PATH="$PATH:/home/st/.lmstudio/bin"
# End of LM Studio CLI section

# The following lines have been added by Docker Desktop to enable Docker CLI completions.
fpath=(/Users/Facilioo/.docker/completions $fpath)
autoload -Uz compinit
compinit
# End of Docker CLI completions
