#!/bin/sh
# Put Homebrew first on PATH, ahead of any native copy of a Package, wherever this
# Machine keeps it. Sourced by .zshrc and .bashrc.
for _dotfiles_brew in /opt/homebrew/bin/brew /usr/local/bin/brew \
    /home/linuxbrew/.linuxbrew/bin/brew "$HOME/.linuxbrew/bin/brew"; do
    if [ -x "$_dotfiles_brew" ]; then
        eval "$("$_dotfiles_brew" shellenv)"
        break
    fi
done
unset _dotfiles_brew

# Executables of gems installed with Homebrew's ruby (docs/adr/0005). Globbed, not asked of
# `gem`, so a shell starts without running Ruby; the last match is the newest Ruby minor.
if [ -n "${HOMEBREW_PREFIX:-}" ]; then
    _dotfiles_gembin=""
    for _dotfiles_dir in "$HOMEBREW_PREFIX"/lib/ruby/gems/*/bin; do
        [ -d "$_dotfiles_dir" ] && _dotfiles_gembin="$_dotfiles_dir"
    done
    case ":$PATH:" in
    *":$_dotfiles_gembin:"*) ;;
    *) [ -z "$_dotfiles_gembin" ] || PATH="$_dotfiles_gembin:$PATH" ;;
    esac
    unset _dotfiles_gembin _dotfiles_dir
fi

# Apply writes the Brewfile here. Without this, `brew bundle --global` looks under
# $XDG_CONFIG_HOME/homebrew, which .zshrc sets.
export HOMEBREW_BUNDLE_FILE_GLOBAL="$HOME/.Brewfile"
