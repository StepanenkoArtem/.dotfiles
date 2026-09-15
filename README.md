# .dotfiles

My personal config files, portable across machines.

## Layout

```
.dotfiles/
├── nvim/          # Neovim (LazyVim) config — symlinked to ~/.config/nvim
├── rex/           # Rex terminal config (init.lua) — symlinked to ~/.config/rex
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

Then run `rex config reload` to apply the Rex config. Neovim will auto-install LazyVim plugins on first launch.

## Editing

Edit files directly inside `~/.dotfiles/` — `~/.config/nvim` and `~/.config/rex` are symlinks, so changes are seen
immediately. Rex doesn't watch its config: apply `init.lua` with `rex config reload` (or `ctrl+a r`).

Not in this repo: settings changed in the Rex app's Settings window live in macOS defaults (`com.superlogical.rex`), and
shortcuts set in the app (such as the F19 show/hide hotkey) in
`~/Library/Application Support/com.superlogical.rex/Shortcuts/shortcuts.json`. A shortcut set in the app wins over
`init.lua`.

## Adding a new tool

1. Create a folder for it (e.g. `atuin/`)
2. Add a `link` call in `install.sh` for its target path
3. Commit
