#!/usr/bin/env bash
# Install packages, link this repo into $HOME with GNU Stow, and fetch the
# tmux theme. Linking moves current configs aside. It does not delete them.
#
#   ./bootstrap.sh packages   # apt or pacman
#   ./bootstrap.sh kitty      # kitty, if it is not already installed
#   ./bootstrap.sh link       # backup + stow
#   ./bootstrap.sh plugins    # pinned catppuccin checkout
#   ./bootstrap.sh            # kitty, link, then plugins

set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$repo"

packages=(git stow neovim tmux fzf ripgrep curl tar gcc make jq unzip kitty starship zsh zoxide)
catppuccin_ref="v2.3.2"
catppuccin_dest="${HOME}/.config/tmux/plugins/catppuccin/tmux"

install_packages() {
    if command -v apt-get >/dev/null 2>&1; then
        sudo apt-get update
        sudo apt-get install -y "${packages[@]}" \
            fd-find xclip wl-clipboard \
            zsh-autosuggestions zsh-syntax-highlighting \
            fonts-ubuntu fonts-firacode \
            i3-wm i3status i3lock dmenu picom \
            dex xss-lock nitrogen flameshot playerctl \
            libnotify-bin
    elif command -v pacman >/dev/null 2>&1; then
        sudo pacman -S --needed "${packages[@]}" \
            fd xclip wl-clipboard \
            zsh-autosuggestions zsh-syntax-highlighting \
            ttf-ubuntu-font-family ttf-firacode-nerd \
            i3-wm i3status i3lock dmenu picom \
            dex xss-lock flameshot playerctl \
            libnotify
        # nitrogen is optional wallpaper restore. It is in apt, and on Arch it
        # lives in the AUR, so install it only when pacman already knows it.
        if pacman -Si nitrogen >/dev/null 2>&1; then
            sudo pacman -S --needed nitrogen
        fi
    else
        echo "Install these yourself, then re-run: ${packages[*]} fd xclip" >&2
        exit 1
    fi
}

move_aside() {
    local path="$1"
    if [[ -e "$path" || -L "$path" ]]; then
        local dest="${path}.bak.$(date +%Y%m%d%H%M%S)"
        echo "backup ${path} -> ${dest}"
        mv "$path" "$dest"
    fi
}

# A symlink is already stow's. Only a real file or directory gets backed up.
replace_with_stow() {
    local path="$1"
    if [[ -L "$path" ]]; then
        return 0
    fi
    if [[ -e "$path" ]]; then
        move_aside "$path"
    fi
}

install_kitty() {
    if command -v kitty >/dev/null 2>&1; then
        echo "kitty already installed: $(kitty --version)"
        return 0
    fi

    local dest="${HOME}/.local/kitty.app"
    curl -fsSL https://sw.kovidgoyal.net/kitty/installer.sh | sh /dev/stdin launch=n
    mkdir -p "${HOME}/.local/bin" "${HOME}/.local/share/applications"
    ln -sfn "${dest}/bin/kitty" "${HOME}/.local/bin/kitty"
    ln -sfn "${dest}/bin/kitten" "${HOME}/.local/bin/kitten"

    local icon="${dest}/share/icons/hicolor/256x256/apps/kitty.png"
    local applications="${HOME}/.local/share/applications"
    cp -f "${dest}/share/applications/kitty.desktop" "${applications}/kitty.desktop"
    cp -f "${dest}/share/applications/kitty-open.desktop" "${applications}/kitty-open.desktop"
    sed -i \
        -e "s|Icon=kitty|Icon=${icon}|g" \
        -e "s|Exec=kitty|Exec=${dest}/bin/kitty|g" \
        -e "s|TryExec=kitty|TryExec=${dest}/bin/kitty|g" \
        "${applications}/kitty.desktop" "${applications}/kitty-open.desktop"
    echo "kitty $("${HOME}/.local/bin/kitty" --version)"
}

link_configs() {
    command -v stow >/dev/null 2>&1 || {
        echo "stow is not installed. Run: ./bootstrap.sh packages" >&2
        exit 1
    }

    # ~/.tmux.conf wins over the XDG file. It has to go before the new config loads.
    if [[ -e "${HOME}/.tmux.conf" || -L "${HOME}/.tmux.conf" ]]; then
        move_aside "${HOME}/.tmux.conf"
    fi
    replace_with_stow "${HOME}/.config/nvim"
    replace_with_stow "${HOME}/.config/i3"
    replace_with_stow "${HOME}/.config/kitty"
    replace_with_stow "${HOME}/.config/starship.toml"
    replace_with_stow "${HOME}/.config/picom"
    replace_with_stow "${HOME}/.config/i3status"
    replace_with_stow "${HOME}/.zshrc"
    replace_with_stow "${HOME}/.zprofile"
    replace_with_stow "${HOME}/.zshenv"
    # Wrong filename. tmux never read this. The plugin checkout next to it stays.
    if [[ -e "${HOME}/.config/tmux/.tmux.conf" || -L "${HOME}/.config/tmux/.tmux.conf" ]]; then
        move_aside "${HOME}/.config/tmux/.tmux.conf"
    fi
    replace_with_stow "${HOME}/.config/tmux/tmux.conf"
    replace_with_stow "${HOME}/.local/bin/tmux-sessionizer"
    replace_with_stow "${HOME}/.local/bin/tmux-clipboard"

    mkdir -p "${HOME}/.config" "${HOME}/.local/bin"
    stow -t "${HOME}" -v nvim tmux bin i3 kitty starship picom i3status zsh

    local local_apps="${HOME}/.config/i3/apps.local.conf"
    if [[ ! -f "${local_apps}" ]]; then
        cp "${repo}/i3/.config/i3/apps.local.conf.example" "${local_apps}"
        echo "created ${local_apps}"
    fi
    echo "linked."
}

install_plugins() {
    mkdir -p "$(dirname "$catppuccin_dest")"
    if [[ -d "${catppuccin_dest}/.git" ]]; then
        # Fetch only the pin. A full --tags fetch fails when a local tag
        # such as "latest" would be clobbered.
        git -C "$catppuccin_dest" fetch --force origin "refs/tags/${catppuccin_ref}:refs/tags/${catppuccin_ref}"
        # The plugin checkout is not user work. File-mode noise in this
        # clone must not block the pin.
        git -C "$catppuccin_dest" checkout --detach --force "$catppuccin_ref"
    else
        git clone --depth 1 --branch "$catppuccin_ref" \
            https://github.com/catppuccin/tmux.git "$catppuccin_dest"
    fi
    echo "catppuccin ${catppuccin_ref} at ${catppuccin_dest}"
}

case "${1:-all}" in
    packages) install_packages ;;
    kitty) install_kitty ;;
    link) link_configs ;;
    plugins) install_plugins ;;
    all) install_kitty; link_configs; install_plugins ;;
    *)
        echo "usage: ./bootstrap.sh [all|packages|kitty|link|plugins]" >&2
        echo "no argument is the same as all: kitty, link, plugins" >&2
        exit 1
        ;;
esac
