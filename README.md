# linux_config

My Neovim, Vim, tmux and git configuration, installable on any Linux or macOS
machine with one command. No root needed for Neovim.

## Install

```sh
git clone https://github.com/sahilbhola14/linux_config.git ~/linux_config
~/linux_config/install.sh
```

Or without cloning first (clones to `~/linux_config`, override with `LINUX_CONFIG_DIR`):

```sh
curl -fsSL https://raw.githubusercontent.com/sahilbhola14/linux_config/master/install.sh | bash
```

What it does:

1. **Neovim ≥ 0.11.** Keeps an existing one if it's new enough. Otherwise uses
   Homebrew on macOS, or downloads the official release into
   `~/.local/opt/nvim` and links it to `~/.local/bin/nvim`, with no sudo
   (set `PREFIX` to change the location).
2. **vim, tmux.** Installs them with the system package manager (brew, apt,
   dnf, yum, pacman, zypper or apk) if they're missing.
3. **Links the config.** Anything already there is moved to
   `<name>.bak.<timestamp>`.

   | link                  | target            |
   |-----------------------|-------------------|
   | `~/.vimrc`            | `vim/vimrc`       |
   | `~/.config/nvim`      | `nvim/`           |
   | `~/.tmux.conf`        | `tmux/tmux.conf`  |
   | `~/.inputrc` (opt-in) | `shell/inputrc`   |

   `~/.gitconfig` is not replaced. An `[include]` of `git/gitconfig`
   (aliases, `core.editor = nvim`) is added at its top, so identity and
   per-machine settings already in it keep priority.
4. **Plugins.** Installs them headlessly with vim-plug.

Re-running is safe. Options:

```sh
./install.sh nvim tmux     # only some components (nvim vim tmux git inputrc all)
./install.sh --no-deps     # don't install binaries, just link + plugins
./install.sh --no-plugins  # skip :PlugInstall
```

If neovim went to `~/.local/bin`, make sure that directory is on your `PATH`.

## Layout

```
install.sh          installer
vim/vimrc           settings shared by Vim and Neovim
vim/plugins.vim     plugin list (vim-plug), nvim-only plugins under has('nvim')
vim/autoload/       vendored vim-plug
vim/colors/         colorschemes (on the runtimepath of both editors)
nvim/init.lua       sources vim/vimrc, then lua/lsp.lua
nvim/lua/lsp.lua    LSP (pyright, clangd, texlab) + nvim-cmp
tmux/tmux.conf      tmux, with vim-tmux-navigator bindings (Ctrl-h/j/k/l)
git/gitconfig       git aliases (st, co, br, ci, sw, df, lg, unstage, last, amend)
shell/inputrc       readline vi-mode
```

Plugins live outside the repo: `~/.vim/plugged` for Vim,
`~/.local/share/nvim/plugged` for Neovim. Undo history goes to
`~/.vim/undo` and `~/.local/state/nvim/undo`.

## Notes

- **Language servers** aren't installed by the script. Put `pyright`,
  `clangd` and `texlab` on your `PATH` if you want them.
- **Machine-specific tmux settings** go in `~/.tmux.local.conf`, which is
  loaded if it exists.
- **Changing plugins:** edit `vim/plugins.vim`, then run `:PlugInstall` /
  `:PlugClean`.
