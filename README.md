# .dotfiles

My personal config files, portable across machines.

## Layout

```
.dotfiles/
├── nvim/          # Neovim (LazyVim) config — symlinked to ~/.config/nvim
├── install.sh     # bootstrap script for a fresh machine
├── LICENSE
└── README.md
```

## Install on a fresh machine

```sh
git clone git@github.com:StepanenkoArtem/.dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./install.sh
```

Neovim will auto-install LazyVim plugins on first launch.

## Editing

Edit files directly inside `~/.dotfiles/` — `~/.config/nvim` is a symlink, so
changes are seen immediately.

## Adding a new tool

1. Create a folder for it (e.g. `zsh/`)
2. Add a `link` call in `install.sh` for its target path
3. Commit
