#!/usr/bin/env bash
# Install Sahil's neovim / vim / tmux / git config on any Linux or macOS machine.
#
#   ./install.sh                 # nvim + vim + tmux + git (default)
#   ./install.sh nvim tmux       # only some components
#   ./install.sh all             # everything, including inputrc
#   ./install.sh --no-deps       # only link configs + install plugins
#
# Safe to re-run: existing files are moved to <name>.bak.<timestamp>,
# links that already point here are left alone.
set -euo pipefail

REPO_URL="https://github.com/sahilbhola14/linux_config.git"
NVIM_MIN_VERSION="0.11.0"          # current nvim-lspconfig needs >= 0.11
PREFIX="${PREFIX:-$HOME/.local}"   # user-local install dir for neovim (no sudo)
XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
STAMP="$(date +%Y%m%d-%H%M%S)"

# ---------------------------------------------------------------- output ----
if [ -t 1 ]; then
    C_B=$'\033[1m' C_G=$'\033[32m' C_Y=$'\033[33m' C_R=$'\033[31m' C_0=$'\033[0m'
else
    C_B="" C_G="" C_Y="" C_R="" C_0=""
fi
step() { printf '\n%s==> %s%s\n' "$C_B" "$*" "$C_0"; }
info() { printf '    %s\n' "$*"; }
ok()   { printf '    %s✓%s %s\n' "$C_G" "$C_0" "$*"; }
warn() { printf '    %s!%s %s\n' "$C_Y" "$C_0" "$*" >&2; WARNINGS+=("$*"); }
die()  { printf '%serror:%s %s\n' "$C_R" "$C_0" "$*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }
WARNINGS=()

usage() {
    sed -n '2,10s/^# \{0,1\}//p' "$0"
    cat <<EOF
Components: nvim vim tmux git inputrc all   (default: nvim vim tmux git)
Options:
  --no-deps      don't install neovim/vim/tmux binaries
  --no-plugins   don't run :PlugInstall
  -h, --help     show this help
Environment:
  PREFIX         where neovim is installed if needed (default: ~/.local)
EOF
}

# -------------------------------------------------------------- bootstrap ---
# Allow `curl -fsSL <raw url>/install.sh | bash`: clone the repo, re-run from it.
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd -P || true)"
if [ -z "$REPO_DIR" ] || [ ! -f "$REPO_DIR/vim/vimrc" ]; then
    have git || die "git is required"
    REPO_DIR="${LINUX_CONFIG_DIR:-$HOME/linux_config}"
    if [ ! -d "$REPO_DIR/.git" ]; then
        echo "Cloning $REPO_URL -> $REPO_DIR"
        git clone --depth 1 "$REPO_URL" "$REPO_DIR"
    fi
    exec bash "$REPO_DIR/install.sh" "$@"
fi

# ------------------------------------------------------------------ args ----
WITH_DEPS=1 WITH_PLUGINS=1
COMPONENTS=()
for arg in "$@"; do
    case "$arg" in
        --no-deps) WITH_DEPS=0 ;;
        --no-plugins) WITH_PLUGINS=0 ;;
        -h|--help) usage; exit 0 ;;
        all) COMPONENTS+=(nvim vim tmux git inputrc) ;;
        nvim|vim|tmux|git|inputrc) COMPONENTS+=("$arg") ;;
        *) usage >&2; die "unknown argument: $arg" ;;
    esac
done
[ ${#COMPONENTS[@]} -eq 0 ] && COMPONENTS=(nvim vim tmux git)
want() { local c; for c in "${COMPONENTS[@]}"; do [ "$c" = "$1" ] && return 0; done; return 1; }

OS="$(uname -s)"
ARCH="$(uname -m)"
case "$OS" in Linux|Darwin) ;; *) die "unsupported OS: $OS" ;; esac

# --------------------------------------------------------------- helpers ----
# version_ge A B: true if version A >= B (numeric dotted versions)
version_ge() {
    local IFS=. i x y
    local -a a b
    read -r -a a <<<"${1%%[-+]*}"
    read -r -a b <<<"${2%%[-+]*}"
    for i in 0 1 2; do
        x="${a[i]:-0}"; x="${x//[^0-9]/}"; x="$((10#${x:-0}))"
        y="${b[i]:-0}"; y="${y//[^0-9]/}"; y="$((10#${y:-0}))"
        [ "$x" -gt "$y" ] && return 0
        [ "$x" -lt "$y" ] && return 1
    done
    return 0
}

nvim_version() { "$1" --version 2>/dev/null | head -n1 | sed -E 's/^NVIM v?//'; }

# pkg_install PKG: install with the system package manager (sudo if needed)
pkg_install() {
    local pkg="$1" sudo=""
    if have brew; then brew install "$pkg"; return; fi
    if [ "$(id -u)" -ne 0 ]; then
        if have sudo; then sudo="sudo"; else
            warn "no root/sudo: install '$pkg' yourself"; return 1
        fi
    fi
    if   have apt-get; then $sudo apt-get update -qq && $sudo apt-get install -y "$pkg"
    elif have dnf;     then $sudo dnf install -y "$pkg"
    elif have yum;     then $sudo yum install -y "$pkg"
    elif have pacman;  then $sudo pacman -S --noconfirm --needed "$pkg"
    elif have zypper;  then $sudo zypper --non-interactive install "$pkg"
    elif have apk;     then $sudo apk add "$pkg"
    else warn "no known package manager: install '$pkg' yourself"; return 1
    fi
}

# link SRC DST: symlink DST -> SRC, backing up whatever was at DST
link() {
    local src="$1" dst="$2"
    if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
        ok "$dst (already linked)"; return
    fi
    mkdir -p "$(dirname "$dst")"
    if [ -e "$dst" ] || [ -L "$dst" ]; then
        mv "$dst" "$dst.bak.$STAMP"
        info "backed up old $dst -> $dst.bak.$STAMP"
    fi
    ln -s "$src" "$dst"
    ok "$dst -> $src"
}

# git_include: make ~/.gitconfig include the repo's git/gitconfig. The include
# goes at the TOP, so settings already in ~/.gitconfig (identity, per-machine
# overrides) still win. ~/.gitconfig itself is never replaced.
git_include() {
    local inc="$REPO_DIR/git/gitconfig" cfg="$HOME/.gitconfig" tmp
    have git || { warn "git not found: skipping git config"; return; }
    if git config --global --get-all include.path 2>/dev/null | grep -qxF "$inc"; then
        ok "$cfg includes $inc (already)"; return
    fi
    if [ -f "$cfg" ]; then
        cp "$cfg" "$cfg.bak.$STAMP"
        info "backed up $cfg -> $cfg.bak.$STAMP"
    fi
    tmp="$(mktemp)"
    printf '[include]\n\tpath = %s\n' "$inc" >"$tmp"
    [ -f "$cfg" ] && cat "$cfg" >>"$tmp"
    cat "$tmp" >"$cfg" && rm -f "$tmp"
    ok "$cfg now includes $inc"
}

# ------------------------------------------------------------- binaries -----
NVIM_BIN=""

install_nvim_release() {
    local os arch url tmp
    case "$OS" in Linux) os=linux ;; Darwin) os=macos ;; esac
    case "$ARCH" in
        x86_64|amd64) arch=x86_64 ;;
        aarch64|arm64) arch=arm64 ;;
        *) warn "no prebuilt neovim for $ARCH: install neovim >= $NVIM_MIN_VERSION yourself"; return 1 ;;
    esac
    have curl || die "curl is required to download neovim"
    url="https://github.com/neovim/neovim/releases/latest/download/nvim-$os-$arch.tar.gz"
    tmp="$(mktemp -d)"
    info "downloading $url"
    curl -fL --retry 3 --progress-bar -o "$tmp/nvim.tar.gz" "$url"
    tar -xzf "$tmp/nvim.tar.gz" -C "$tmp"
    mkdir -p "$PREFIX/opt" "$PREFIX/bin"
    rm -rf "$PREFIX/opt/nvim"
    mv "$tmp/nvim-$os-$arch" "$PREFIX/opt/nvim"
    rm -rf "$tmp"
    ln -sfn "$PREFIX/opt/nvim/bin/nvim" "$PREFIX/bin/nvim"
    if ! "$PREFIX/bin/nvim" --version >/dev/null 2>&1; then
        warn "downloaded neovim does not run here (old glibc?): install neovim >= $NVIM_MIN_VERSION another way"
        return 1
    fi
    NVIM_BIN="$PREFIX/bin/nvim"
    ok "neovim $(nvim_version "$NVIM_BIN") installed in $PREFIX/opt/nvim"
}

ensure_nvim() {
    step "neovim"
    local cur=""
    if have nvim; then cur="$(nvim_version nvim)"; fi
    if [ -x "$PREFIX/bin/nvim" ] && version_ge "$(nvim_version "$PREFIX/bin/nvim")" "$NVIM_MIN_VERSION"; then
        NVIM_BIN="$PREFIX/bin/nvim"
    elif [ -n "$cur" ] && version_ge "$cur" "$NVIM_MIN_VERSION"; then
        NVIM_BIN="$(command -v nvim)"
    fi
    if [ -n "$NVIM_BIN" ]; then
        ok "neovim $(nvim_version "$NVIM_BIN") ($NVIM_BIN)"; return
    fi
    [ -n "$cur" ] && info "found neovim $cur, need >= $NVIM_MIN_VERSION"
    if [ "$WITH_DEPS" -eq 0 ]; then
        warn "neovim >= $NVIM_MIN_VERSION not found (skipped: --no-deps)"
        have nvim && NVIM_BIN="$(command -v nvim)"
        return 0
    fi
    # Homebrew keeps neovim current on macOS; elsewhere use the official
    # release tarball (distro packages are usually too old).
    if [ "$OS" = Darwin ] && have brew; then
        if brew list neovim >/dev/null 2>&1; then brew upgrade neovim || true; else brew install neovim; fi
        NVIM_BIN="$(brew --prefix)/bin/nvim"
        ok "neovim $(nvim_version "$NVIM_BIN") (homebrew)"
    else
        install_nvim_release || { have nvim && NVIM_BIN="$(command -v nvim)"; return 0; }
    fi
}

ensure_pkg() {   # ensure_pkg COMMAND [PACKAGE]
    local cmd="$1" pkg="${2:-$1}"
    if have "$cmd"; then ok "$cmd found ($(command -v "$cmd"))"; return; fi
    if [ "$WITH_DEPS" -eq 0 ]; then warn "$cmd not installed (skipped: --no-deps)"; return; fi
    info "installing $pkg"
    if pkg_install "$pkg" && have "$cmd"; then ok "$cmd installed"
    else warn "could not install $cmd"; fi
}

# --------------------------------------------------------------- plugins ----
plugins_nvim() {
    [ -n "$NVIM_BIN" ] || { warn "neovim not available: skipping its plugins"; return; }
    info "neovim: PlugInstall (this can take a minute)"
    if "$NVIM_BIN" --headless -c 'PlugInstall --sync' -c 'qa!' >/dev/null 2>&1; then
        ok "neovim plugins installed"
    else
        warn "neovim PlugInstall reported errors: run :PlugInstall inside nvim"
    fi
}

plugins_vim() {
    have vim || { warn "vim not available: skipping its plugins"; return; }
    info "vim: PlugInstall"
    if vim -E -s -u "$HOME/.vimrc" -i NONE -c 'PlugInstall --sync' -c 'qa!' >/dev/null 2>&1; then
        ok "vim plugins installed"
    else
        warn "vim PlugInstall reported errors: run :PlugInstall inside vim"
    fi
}

# ------------------------------------------------------------------ main ----
printf '%sInstalling config from %s%s (%s %s; components: %s)\n' \
    "$C_B" "$REPO_DIR" "$C_0" "$OS" "$ARCH" "${COMPONENTS[*]}"
have git || warn "git not found: vim-plug needs it to download plugins"

if want nvim; then ensure_nvim; fi
if want vim;  then step "vim";  ensure_pkg vim; fi
if want tmux; then step "tmux"; ensure_pkg tmux; fi

step "Linking config files"
if want vim || want nvim; then
    link "$REPO_DIR/vim/vimrc" "$HOME/.vimrc"
fi
if want nvim;    then link "$REPO_DIR/nvim" "$XDG_CONFIG_HOME/nvim"; fi
if want tmux;    then link "$REPO_DIR/tmux/tmux.conf" "$HOME/.tmux.conf"; fi
if want inputrc; then link "$REPO_DIR/shell/inputrc" "$HOME/.inputrc"; fi
if want git;     then git_include; fi

if [ "$WITH_PLUGINS" -eq 1 ] && { want vim || want nvim; }; then
    step "Plugins"
    if want nvim; then plugins_nvim; fi
    if want vim;  then plugins_vim; fi
fi

if want tmux && [ -n "${TMUX:-}" ] && have tmux; then
    tmux source-file "$HOME/.tmux.conf" >/dev/null 2>&1 && info "reloaded running tmux server"
fi

step "Done"
if [ -n "$NVIM_BIN" ] && [ "$NVIM_BIN" = "$PREFIX/bin/nvim" ]; then
    case ":$PATH:" in
        *":$PREFIX/bin:"*)
            [ "$(command -v nvim)" = "$PREFIX/bin/nvim" ] ||
                warn "another nvim ($(command -v nvim)) comes before $PREFIX/bin in PATH" ;;
        *) warn "add $PREFIX/bin to PATH, e.g. in ~/.bashrc or ~/.zshrc:  export PATH=\"$PREFIX/bin:\$PATH\"" ;;
    esac
fi
if [ ${#WARNINGS[@]} -gt 0 ]; then
    printf '%sWarnings:%s\n' "$C_Y" "$C_0"
    printf '  - %s\n' "${WARNINGS[@]}"
fi
info "Language servers (pyright, clangd, texlab) are not installed by this script."
