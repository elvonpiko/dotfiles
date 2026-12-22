# Login shells. Node lives in ~/.local/node on this setup.
if [[ -d "$HOME/.local/node/bin" ]]; then
    export PATH="$HOME/.local/node/bin:$PATH"
fi

export PATH="$HOME/.local/bin:$PATH"
