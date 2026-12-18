#!/bin/sh
# Symlink dotfiles from this repo into $HOME.
# Anything already at a target that isn't the right symlink is moved aside to
# <target>.bak-<timestamp> first, so nothing is lost.
set -eu

repo=$(cd "$(dirname "$0")" && pwd)
stamp=$(date +%Y%m%d%H%M%S)

git -C "$repo" submodule update --init --recursive

link() {
  src="$repo/$1" dst="${2:-$HOME/$1}"
  if [ "$(readlink "$dst" 2>/dev/null)" = "$src" ]; then
    echo "ok      $dst"
    return
  fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    mv "$dst" "$dst.bak-$stamp"
    echo "backup  $dst -> $dst.bak-$stamp"
  fi
  ln -s "$src" "$dst"
  echo "link    $dst -> $src"
}

link .vimrc
# keep existing undo history/swap files when replacing a real ~/.vim
if [ ! -L "$HOME/.vim" ] && [ -d "$HOME/.vim/state" ] && [ ! -e "$repo/.vim/state" ]; then
  mv "$HOME/.vim/state" "$repo/.vim/state"
fi
link .vim

config_home=${XDG_CONFIG_HOME:-$HOME/.config}
mkdir -p "$config_home"
link .config/nvim "$config_home/nvim"

# Emacs: link only the config files; elpa/ and other runtime state stay local
mkdir -p "$HOME/.emacs.d"
link .emacs.d/init.el
link .emacs.d/emacs-custom.el
