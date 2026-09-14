#!/usr/bin/env bash
# Bootstrap dotfiles on a fresh machine.
#
# What this script does:
#   1. Symlink ~/.config/nvim    -> $REPO_DIR/nvim
#   2. Symlink ~/.config/ghostty -> $REPO_DIR/ghostty
#   3. Symlink herdr's authored files into ~/.config/herdr (not the whole dir)
#   4. Install herdr plugins that are not registered yet

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Create or refresh a symlink. Idempotent: if $target already points at $source,
# skips. If $target exists otherwise, backs it up to ${target}.backup.<timestamp>
# before creating the symlink.
link() {
  local source="$1"
  local target="$2"
  local timestamp
  timestamp="$(date +%Y%m%d-%H%M%S)"

  mkdir -p "$(dirname "$target")"

  if [ -L "$target" ] && [ "$(readlink "$target")" = "$source" ]; then
    echo "✓ $target already linked correctly — skipping"
  elif [ -e "$target" ] || [ -L "$target" ]; then
    echo "→ backing up $target -> ${target}.backup.${timestamp}"
    mv "$target" "${target}.backup.${timestamp}"
    ln -s "$source" "$target"
    echo "✓ linked $target -> $source"
  else
    ln -s "$source" "$target"
    echo "✓ linked $target -> $source"
  fi
}

# --- Step 1: symlinks --------------------------------------------------------
link "$REPO_DIR/nvim" "$HOME/.config/nvim"
link "$REPO_DIR/ghostty" "$HOME/.config/ghostty"

# herdr keeps sockets, logs, session.json and plugins.json beside its config, so
# link only the files we author.
HERDR_DIR="$HOME/.config/herdr"
link "$REPO_DIR/herdr/config.toml" "$HERDR_DIR/config.toml"
link "$REPO_DIR/herdr/plugins/config/persiyanov.reviewr/config.toml" \
  "$HERDR_DIR/plugins/config/persiyanov.reviewr/config.toml"
link "$REPO_DIR/herdr/local-plugins/reviewr-autoopen" "$HERDR_DIR/local-plugins/reviewr-autoopen"

# --- Step 2: herdr plugins ---------------------------------------------------
if command -v herdr >/dev/null 2>&1; then
  plugins="$(herdr plugin list 2>/dev/null || true)"
  if ! grep -qF -- '- persiyanov.reviewr ' <<<"$plugins"; then
    herdr plugin install persiyanov/herdr-reviewr --yes
  else
    echo "✓ herdr plugin persiyanov.reviewr already installed — skipping"
  fi
  if ! grep -qF -- '- local.reviewr-autoopen ' <<<"$plugins"; then
    herdr plugin link "$HERDR_DIR/local-plugins/reviewr-autoopen"
  else
    echo "✓ herdr plugin local.reviewr-autoopen already linked — skipping"
  fi
else
  echo "! herdr not found — skipping plugin install (rerun after installing herdr)"
fi

echo
echo "Done. Neovim will install its plugins on first launch."
