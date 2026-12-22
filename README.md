# dotfiles

This is my Neovim, tmux, i3, Kitty, zsh, and Starship setup. [GNU Stow](https://www.gnu.org/software/stow/) links it into `$HOME`. I use the same repo on Ubuntu, Debian, and Arch.

The look is Catppuccin Mocha everywhere: Kitty, Starship, tmux, Neovim, i3, and the i3status bar.

There are no secrets in here. A choice that belongs to one machine goes in a gitignored file.

## Set up a machine

```bash
git clone https://github.com/elvonpiko/dotfiles.git ~/dotfiles
cd ~/dotfiles
./bootstrap.sh packages
./bootstrap.sh
nvim
```

`./bootstrap.sh packages` installs git, stow, neovim, tmux, kitty, starship, zsh, fzf, ripgrep, fd, clipboard tools, jq, i3, picom, and a C toolchain. It uses apt or pacman, so it asks for sudo.

`./bootstrap.sh` on its own does the rest:

1. Uses the Kitty already on `PATH`. If Kitty is missing, it installs Kitty into `~/.local` from the upstream installer. That step does not need root.
2. Moves an existing Neovim, tmux, i3, Kitty, Starship, picom, i3status, or zsh config aside to `*.bak.<date>`, then symlinks this repo into place. Nothing is deleted.
3. Clones the tmux theme at the tag pinned in `bootstrap.sh`.

Opening Neovim once installs the plugins pinned in `lazy-lock.json`.

i3's font is Ubuntu Mono. On Debian or Ubuntu that is `fonts-ubuntu`. On Arch it is `ttf-ubuntu-font-family`. Kitty uses FiraCode Nerd Font.

If `~/.tmux.conf` is still there, tmux ignores this repo. Bootstrap moves that file aside.

## Daily keys

Neovim's leader is space. The keys I already use are the ones in this config.

tmux's prefix is `C-a`. `C-a c` opens a window, `C-a n` goes to the next one, and `C-a x` closes the pane. `C-a k` and `C-a l` move between panes.

i3's modifier is Alt. Focus is `Alt+j`, `Alt+k`, `Alt+l`, `Alt+;`.

| Key | What it does |
| --- | --- |
| `Alt+1` | Browser, on workspace 1 |
| `Alt+2` | Kitty's workspace |
| `Alt+Return` | Open a new Kitty. It lands on workspace 2 |
| `Alt+4` | File manager, on workspace 4 |
| `Alt+8` | VS Code, on workspace 8. The key tells you if `code` is not installed |

The Firefox class in the repo is `firefox_firefox`, which is the Ubuntu snap. Firefox from apt or pacman uses the class `firefox`. Change that on the machine, and leave the key alone.

`C-a f` picks a project from `~/work`, `~/myprojects`, or `$HOME`. `C-a D` opens `TODO.md` in the current directory, or `~/personal/todo.txt`.

## A different program on one machine

Bootstrap creates `~/.config/i3/apps.local.conf` from the example, because i3 will not start if that include is missing. For a command override, copy the other example:

```bash
cp ~/dotfiles/i3/.config/i3/roles.local.conf.example ~/.config/i3/roles.local.conf
```

Nemo instead of Thunar looks like this.

```bash
# ~/.config/i3/roles.local.conf
role_cmd[files]=nemo
role_class[files]=Nemo
```

```
# ~/.config/i3/apps.local.conf
assign [class="Nemo"] 4
```

`Alt+Shift+c` reloads i3. Both of those files are gitignored. The command is one program name, and the class is the window class i3 actually sees. To change the default for every new machine, edit `roles.conf` and the matching `assign` line in `apps.conf`.

## Update

On a machine that is already linked, `git pull` is the config update.

After `nvim +Lazy update`, commit `lazy-lock.json`.

The tmux theme tag is `catppuccin_ref` in `bootstrap.sh`. After changing it, run `./bootstrap.sh plugins`.

`./bootstrap.sh kitty` updates the Kitty binary only when Kitty is not already installed. `./bootstrap.sh link` is safe to re-run. Existing symlinks are left alone.
