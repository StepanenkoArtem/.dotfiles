# .dotfiles

My personal config files, portable across machines.

## Layout

```
.dotfiles/
├── nvim/          # Neovim (LazyVim) config — symlinked to ~/.config/nvim
├── ghostty/       # Ghostty terminal config — symlinked to ~/.config/ghostty
├── tmux/          # tmux config — tmux.conf symlinked to ~/.tmux.conf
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

Then start tmux and press `prefix + I` (capital i) to install tmux plugins via TPM. Neovim will auto-install LazyVim
plugins on first launch.

## Editing

Edit files directly inside `~/.dotfiles/` — `~/.config/nvim`, `~/.config/ghostty`, `~/.config/rex` and `~/.tmux.conf`
are symlinks, so changes are seen immediately. Reload tmux with `prefix + r`. Rex doesn't watch its config: apply
`init.lua` with `rex config reload` (or `ctrl+a r`). Settings changed in the Rex app's Settings window live in macOS
defaults (`com.superlogical.rex`), not in this repo. Ghostty applies its config only on Reload Config (⌘⇧,) or restart.
Keep the config in `~/.config/ghostty` only — a copy under `~/Library/Application Support/com.mitchellh.ghostty/` would
override it.

## Adding a new tool

1. Create a folder for it (e.g. `zsh/`)
2. Add a `link` call in `install.sh` for its target path
3. Commit
