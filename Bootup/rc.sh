#!/bin/bash
set -uo pipefail
source "$(dirname "$0")/lib.sh"

section "RC files"
BACKUP_DIR="$HOME/.system-taiyaar-backup/$(date +%Y%m%d-%H%M%S)"
LOCAL_GITCONFIG="$HOME/.gitconfig.local"

# The shared .gitconfig has no name or email; yours live in ~/.gitconfig.local.
# A name or email found in ~/.gitconfig (an old file, or one set later with
# 'git config --global') is moved there before ~/.gitconfig gets replaced.
if [ -f "$HOME/.gitconfig" ] && [ ! -L "$HOME/.gitconfig" ]; then
    for key in user.name user.email; do
        value="$(git config --file "$HOME/.gitconfig" --get "$key")"
        if [ -n "$value" ] && [ "$value" != "$(git config --file "$LOCAL_GITCONFIG" --get "$key" 2>/dev/null)" ]; then
            git config --file "$LOCAL_GITCONFIG" "$key" "$value"
            ok "Moved git $key to ~/.gitconfig.local"
        fi
    done
fi

# Backs up whatever is at $1 (a file or a stale link) before it gets replaced
backup() {
    if [ -e "$1" ] || [ -L "$1" ]; then
        mkdir -p "$BACKUP_DIR"
        mv "$1" "$BACKUP_DIR/$(basename "$1")"
        warn "Backed up existing $(basename "$1") to $BACKUP_DIR"
    fi
}

# Copied, not linked, so editing them in ~ doesn't change the repo.
# Re-run ./setup.sh rc to pick up repo changes; a copy you edited is backed up first.
for name in .zshrc .zsh_aliases .gitconfig .gitignore_global; do
    source_file="$REPO_DIR/rc files/$name"
    target="$HOME/$name"
    if [ -f "$target" ] && [ ! -L "$target" ] && cmp -s "$source_file" "$target"; then
        ok "$name already up to date"
        continue
    fi
    if [ -L "$target" ] && [ "$target" -ef "$source_file" ]; then
        rm "$target"   # an old link to this repo, nothing to back up
    else
        backup "$target"
    fi
    cp "$source_file" "$target"
    ok "Copied $name"
done

if [ -z "$(git config --file "$LOCAL_GITCONFIG" --get user.email 2>/dev/null)" ]; then
    warn "No git name/email yet. Run './setup.sh essentials' or: git config --file ~/.gitconfig.local user.email you@example.com"
fi
echo "Run 'source ~/.zshrc' or open a new terminal to use them."
