# dotfiles

```sh
git clone --recurse-submodules git@github.com:jnhnum1/dotfiles.git ~/dotfiles
~/dotfiles/install.sh
```

`install.sh` symlinks `~/.vimrc`, `~/.vim`, `~/.emacs.d/init.el` and
`~/.emacs.d/emacs-custom.el` into this repo, backing up whatever was there
before. Rerunning it is safe.

## Vim

Plugin-free apart from [yegappan/lsp](https://github.com/yegappan/lsp), which
is a git submodule at `.vim/pack/plugins/start/lsp`. To update it:

```sh
git -C ~/dotfiles submodule update --remote .vim/pack/plugins/start/lsp
git -C ~/dotfiles commit -am "Update vim lsp plugin"
```

External tools the vimrc uses if they're installed:

```sh
npm install -g pyright             # Python LSP
uv tool install ruff               # Python lint/format LSP
brew install leaf-markdown-viewer  # <leader>p markdown preview
```

Swap, undo and backup files go in `.vim/state/` (gitignored).

## Emacs

Only `init.el` and `emacs-custom.el` are linked. Packages (`elpa/`) and other
state stay in the real `~/.emacs.d`. The first launch installs packages from
MELPA. Customize writes to `emacs-custom.el`, so those changes show up in
`git diff`.

Org capture and agenda use `~/org/`.
