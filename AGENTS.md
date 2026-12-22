# AGENTS.md

Guidance for AI coding agents (Claude Code and others) working in this repo.

## What this repo is

Personal dotfiles for **Neovim, Vim, tmux and git** (plus an opt-in readline
`inputrc`), installable on any Linux or macOS machine with `./install.sh`.
The installer symlinks the configs into `$HOME`, installs Neovim ≥ 0.11
(Homebrew on macOS, otherwise the official release tarball into `~/.local`,
no sudo), installs vim/tmux via the system package manager if missing, and
installs plugins headlessly with vim-plug.

## Layout

| path                | purpose                                                         | linked as         |
|---------------------|-----------------------------------------------------------------|-------------------|
| `install.sh`        | installer (bash, must run on macOS's bash 3.2)                  | —                 |
| `vim/vimrc`         | settings shared by Vim and Neovim; adds `vim/` to runtimepath   | `~/.vimrc`        |
| `vim/plugins.vim`   | vim-plug plugin list; nvim-only plugins inside `if has('nvim')` | —                 |
| `vim/autoload/`     | vendored `plug.vim`                                             | —                 |
| `vim/colors/`       | colorschemes (default: molokai)                                 | —                 |
| `nvim/init.lua`     | sources `vim/vimrc`, then `lua/lsp.lua`                         | `~/.config/nvim`  |
| `nvim/lua/lsp.lua`  | LSP (pyright, clangd, texlab) + nvim-cmp                        | —                 |
| `tmux/tmux.conf`    | tmux config with vim-tmux-navigator bindings                    | `~/.tmux.conf`    |
| `git/gitconfig`     | git aliases + `core.editor`; no identity                        | included from `~/.gitconfig` |
| `shell/inputrc`     | readline vi-mode                                                | `~/.inputrc`      |

Plugins, undo files and other state live **outside** the repo
(`~/.vim/plugged`, `~/.local/share/nvim/plugged`, `~/.vim/undo`,
`~/.local/state/nvim/undo`). Never commit them.

## Rules

- **One source of truth.** Shared editor settings go in `vim/vimrc`, plugins
  in `vim/plugins.vim`. Don't duplicate config between Vim and Neovim.
  Neovim-only Lua goes under `nvim/lua/`.
- **Portability.** `install.sh` must work on Linux (x86_64/arm64) and macOS
  with bash 3.2: no associative arrays, no `${var,,}`, no `mapfile`, guard
  empty arrays under `set -u`, and use no GNU-only flags (`sed -i`,
  `readlink -f`, `sort -V`). It must stay idempotent. Back up existing files
  and never delete them.
- **No root assumptions.** Neovim must install without sudo. Anything that
  needs a package manager has to degrade to a warning.
- **No breakage on first launch.** Configs must load without errors before
  plugins are installed (`pcall(require, ...)`, `silent!`).
- **Paths.** Resolve repo paths from the symlinked file (`resolve()`,
  `stdpath('config')`), never hard-code `~/linux_config` or a username.
- Never symlink or overwrite `~/.gitconfig`, and never put `user.name` or
  `user.email` in `git/gitconfig`: it is included, at the top, so local
  settings win.
- Don't install language servers or change the user's shell rc files from
  `install.sh` unless asked.

## Testing changes

Test against a throwaway `HOME` so the real dotfiles are not touched:

```sh
SB=$(mktemp -d)
env -i HOME="$SB" PATH=/usr/bin:/bin TERM=xterm-256color /bin/bash ./install.sh
env -i HOME="$SB" PATH="$SB/.local/bin:/usr/bin:/bin" nvim --headless -c 'messages' -c 'qa!'
env -i HOME="$SB" PATH=/usr/bin:/bin vim -E -s -u "$SB/.vimrc" -c 'qa!'
tmux -L cfgtest -f tmux/tmux.conf new-session -d 'sleep 1' && tmux -L cfgtest kill-server
bash -n install.sh     # plus shellcheck, if available
```

Run the installer a second time and check that it reports "already linked"
and changes nothing.

## Git

- Default branch is `master`. Commit or push only when the user asks.
- Write short, imperative commit messages (e.g. `Add tmux config`).
- Never commit secrets, plugin directories, undo files, `*.bak.*` backups or
  `__pycache__`.

### Attribution for Claude

Every commit that Claude authors or co-authors must end with this trailer,
after a blank line:

```
Co-Authored-By: Claude <noreply@anthropic.com>
```

Pull requests Claude opens end their description with:

```
🤖 Generated with [Claude Code](https://claude.com/claude-code)
```

Example:

```
Pin neovim version in installer

Add NVIM_VERSION so every machine gets the same release.

Co-Authored-By: Claude <noreply@anthropic.com>
```

Other agents follow the same pattern with their own name.
