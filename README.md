# .dotfiles

My personal config files, portable across machines.

## Layout

```
.dotfiles/
├── nvim/          # Neovim (LazyVim) config — symlinked to ~/.config/nvim
├── ghostty/       # Ghostty terminal config — symlinked to ~/.config/ghostty
├── herdr/         # herdr config + plugins — individual files symlinked into ~/.config/herdr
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

Edit files directly inside `~/.dotfiles/` — `~/.config/nvim` and `~/.config/ghostty` are symlinks, so changes are seen
immediately. Ghostty applies its config only on Reload Config (⌘⇧,) or restart. Keep the config in `~/.config/ghostty`
only — a copy under `~/Library/Application Support/com.mitchellh.ghostty/` would override it.

herdr stores runtime state (sockets, logs, `session.json`, `plugins.json`, cloned GitHub plugins) in `~/.config/herdr`
too, so only authored files are linked: `config.toml`, the `reviewr-autoopen` local plugin, and reviewr's plugin config.
Apply config changes with `herdr server reload-config` (or `prefix+r`). Changing settings from herdr's own UI or running
`herdr config reset-keys` may replace the `config.toml` symlink with a regular file — if so, copy the changes back into
the repo and rerun `./install.sh`. Plugins are installed by `install.sh` when missing.

## Adding a new tool

1. Create a folder for it (e.g. `zsh/`)
2. Add a `link` call in `install.sh` for its target path
3. Commit
