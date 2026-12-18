# dotfiles

```sh
git clone --recurse-submodules git@github.com:jnhnum1/dotfiles.git ~/dotfiles
~/dotfiles/install.sh
```

`install.sh` initializes the plugin submodules and symlinks `~/.config/nvim`,
`~/.vimrc`, `~/.vim`, `~/.emacs.d/init.el` and `~/.emacs.d/emacs-custom.el`
into this repo. Neovim uses `$XDG_CONFIG_HOME/nvim` when set. Existing targets
are backed up with a timestamp. Rerunning the installer is safe.

## Neovim and Vim

Both editors share `.vim/common.vim` and the TeX filetype plugin. Space is
the leader key. Use `Space w` to save, `Space e` to browse files and
`Space p` to toggle a live Markdown preview. While the preview is open,
edits are saved automatically.

Optional tools for both editors:

```sh
npm install -g pyright             # Python language server
uv tool install ruff               # Python linting and formatting
brew install leaf-markdown-viewer  # Markdown preview
```

### Neovim

`.config/nvim/init.lua` uses Neovim's built-in LSP client (0.11+).
Use `gd` to jump to a definition, `gD` to peek, `gr` for references,
`Space rn` to rename and `Space =` to format a file or selection.
Swap, undo and backup files use Neovim's state directory.

[critic.nvim](https://github.com/AlexBurdu/critic.nvim) highlights CriticMarkup
in Markdown. Select text or place the cursor on a character, then use
`Space cc` to comment, `Space ch` to highlight, `Space ci` to mark an insertion,
`Space cd` to mark a deletion or `Space cs` to suggest a replacement.

`:CriticHarvest!` copies the current buffer's annotations to the clipboard
and strips the markup, restoring the original text. `Space cy` does this
across **all listed, loaded file buffers**. Close live previews first if you
want to review the changes before saving.

To update the plugin:

```sh
git -C ~/dotfiles submodule update --remote .config/nvim/pack/plugins/start/critic.nvim
git -C ~/dotfiles commit -m "Update critic.nvim" -- .config/nvim/pack/plugins/start/critic.nvim
```

### Vim

Plugin-free apart from [yegappan/lsp](https://github.com/yegappan/lsp), which
is a git submodule at `.vim/pack/plugins/start/lsp`. To update it:

```sh
git -C ~/dotfiles submodule update --remote .vim/pack/plugins/start/lsp
git -C ~/dotfiles commit -am "Update vim lsp plugin"
```

Swap, undo and backup files go in `.vim/state/` (gitignored).

## Emacs

Only `init.el` and `emacs-custom.el` are linked. Packages (`elpa/`) and other
state stay in the real `~/.emacs.d`. The first launch installs packages from
MELPA. Customize writes to `emacs-custom.el`, so those changes show up in
`git diff`.

Org capture and agenda use `~/org/`.
