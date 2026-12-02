#!/usr/bin/env bash
# Sets up nvim and tmux from dotfiles without sudo (x86_64 Linux).
# Usage: bash <(curl -fsSL https://raw.githubusercontent.com/ertugruldasgin/dotfiles/master/lab.sh)
set -euo pipefail

DIR="$HOME/dotfiles"
BIN="$HOME/.local/bin"
mkdir -p "$BIN"
export PATH="$BIN:$PATH"

# dotfiles
if [ -d "$DIR/.git" ]; then
    git -C "$DIR" pull --ff-only -q
else
    git clone --depth 1 -q https://github.com/ertugruldasgin/dotfiles.git "$DIR"
fi

# neovim 0.11+
if ! nvim --version 2>/dev/null | head -1 | grep -qE 'v0\.(1[1-9]|[2-9][0-9])'; then
    curl -fsSL https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz |
        tar xz -C "$HOME/.local" --strip-components=1
fi

# tree-sitter CLI, needed to compile parsers
if ! command -v tree-sitter >/dev/null; then
    curl -fsSL https://github.com/tree-sitter/tree-sitter/releases/latest/download/tree-sitter-linux-x64.gz |
        gunzip >"$BIN/tree-sitter"
    chmod +x "$BIN/tree-sitter"
fi

# symlink configs, backing up whatever is already there
link() {
    [ "$(readlink "$2")" = "$1" ] && return
    { [ -e "$2" ] || [ -L "$2" ]; } && mv "$2" "$2.bak"
    mkdir -p "$(dirname "$2")"
    ln -s "$1" "$2"
}
link "$DIR/home/dot_config/nvim" "$HOME/.config/nvim"
link "$DIR/home/dot_config/tmux/tmux.conf" "$HOME/.config/tmux/tmux.conf"

# tmux plugins
for p in tmux-resurrect tmux-continuum; do
    [ -d "$HOME/.config/tmux/plugins/$p" ] ||
        git clone --depth 1 -q "https://github.com/tmux-plugins/$p" "$HOME/.config/tmux/plugins/$p"
done

grep -qs '.local/bin' "$HOME/.bashrc" || echo 'export PATH="$HOME/.local/bin:$PATH"' >>"$HOME/.bashrc"

nvim --headless "+Lazy! sync" +qa </dev/null >/dev/null 2>&1 || true
echo "done, open a new shell"
