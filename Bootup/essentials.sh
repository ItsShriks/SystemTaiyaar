#!/bin/bash
set -uo pipefail
source "$(dirname "$0")/lib.sh"

section "Homebrew"
if command -v brew >/dev/null; then
    ok "Homebrew already installed"
else
    # The installer uses sudo, so it needs an admin account and a terminal
    id -Gn | tr ' ' '\n' | grep -qx admin \
        || die "Homebrew needs an admin account. Log in as an admin, or ask one to make you an admin in System Settings > Users & Groups."
    [ -t 0 ] || die "The Homebrew installer asks for your password, so run ./setup.sh essentials from a terminal."
    echo "The Homebrew installer will ask for your Mac password and to press RETURN."
    # Also installs the Xcode Command Line Tools
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" \
        || die "Homebrew install failed, see its messages above"
    load_brew || die "Homebrew installed but brew was not found in /opt/homebrew or /usr/local"
fi
brew --version >/dev/null 2>&1 || die "brew is installed but does not run. Try: brew doctor"
ok "$(brew --version | head -1) in $(brew --prefix)"

# Login shells (a new Terminal window) read ~/.zprofile; rc files/.zshrc covers the rest
if ! grep -qs "brew shellenv" "$HOME/.zprofile"; then
    echo "eval \"\$($(command -v brew) shellenv zsh)\"" >> "$HOME/.zprofile"
    ok "Added Homebrew to ~/.zprofile"
fi

section "Essentials"
brew install git node || die "brew install failed"
ok "Essentials installed"

section "Git identity"
# Saved in ~/.gitconfig.local, which the shared rc files/.gitconfig includes.
# 'git config --get' (no --file) also finds a name set in an older ~/.gitconfig.
LOCAL_GITCONFIG="$HOME/.gitconfig.local"
for key in user.name user.email; do
    if [ -z "$(git config --get "$key")" ] && [ -t 0 ]; then
        read -r -p "git $key: " value
        [ -n "$value" ] && git config --file "$LOCAL_GITCONFIG" "$key" "$value"
    fi
    echo "$key = $(git config --get "$key")"
done
