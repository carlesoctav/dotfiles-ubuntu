#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ "$(id -u)" -eq 0 ]; then
    SUDO=""
else
    SUDO="sudo"
fi

$SUDO apt-get update
$SUDO apt-get install -y tmux curl tar ca-certificates

case "$(uname -m)" in
    x86_64)  ARCH="x86_64" ;;
    aarch64) ARCH="arm64" ;;
    *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac

TMP_TAR="$(mktemp /tmp/nvim.XXXXXX.tar.gz)"
trap 'rm -f "$TMP_TAR"' EXIT

curl -fsSL "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-${ARCH}.tar.gz" -o "$TMP_TAR"
$SUDO rm -rf /opt/nvim
$SUDO mkdir -p /opt/nvim
$SUDO tar -C /opt/nvim --strip-components=1 -xzf "$TMP_TAR"
$SUDO ln -sf /opt/nvim/bin/nvim /usr/local/bin/nvim

ln -sf "${DOTFILES_DIR}/.tmux.conf" "${HOME}/.tmux.conf"
mkdir -p "${HOME}/.config"
ln -sfn "${DOTFILES_DIR}/.config/nvim" "${HOME}/.config/nvim"

echo "Done: $(nvim --version | head -n 1), $(tmux -V)"
