# Interactive zsh. Prompt is Starship. Theme is Catppuccin Mocha.

HISTFILE="$HOME/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000

setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt SHARE_HISTORY
setopt AUTO_CD
setopt INTERACTIVE_COMMENTS

autoload -Uz compinit
compinit

bindkey -e

export EDITOR=nvim
export VISUAL=nvim
export PATH="$HOME/.local/bin:$PATH"

if [[ -d "$HOME/.local/node/bin" ]]; then
    export PATH="$HOME/.local/node/bin:$PATH"
fi

# Arch ships these under /usr/share/zsh/plugins. Debian and Ubuntu use
# /usr/share/zsh-autosuggestions and /usr/share/zsh-syntax-highlighting.
for plugin in \
    /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh \
    /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
do
    if [[ -r "$plugin" ]]; then
        source "$plugin"
        break
    fi
done

for plugin in \
    /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
    /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
do
    if [[ -r "$plugin" ]]; then
        source "$plugin"
        break
    fi
done

if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init zsh)"
fi

# fzf --zsh binds zle widgets. Skip it when zsh is not a real terminal.
if command -v fzf >/dev/null 2>&1 && [[ -o interactive ]] && [[ -t 0 ]]; then
    source <(fzf --zsh)
fi

if command -v starship >/dev/null 2>&1; then
    eval "$(starship init zsh)"
fi
