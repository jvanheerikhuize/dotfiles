#!/usr/bin/env bash
# Tests src/setup-git-identity.sh against a throwaway HOME.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
unset GIT_CONFIG_GLOBAL XDG_CONFIG_HOME NON_INTERACTIVE DRY_RUN
export GIT_CONFIG_NOSYSTEM=1

fail() { echo "FAIL: $1" >&2; exit 1; }
setup() { "${ROOT}/src/setup-git-identity.sh" 2>&1; }
identity() { git config --global --includes "user.$1"; }

# Managed ~/.gitconfig (symlink into the repo)
export HOME="${TMP}/managed"
mkdir "$HOME"
ln -s "${ROOT}/dotfiles/.gitconfig" "${HOME}/.gitconfig"
git config --file "${HOME}/.gitconfig.local" local.extra keep
cp "${ROOT}/dotfiles/.gitconfig" "${TMP}/gitconfig.orig"

printf 'Test User\ntest@example.com\n' | setup >/dev/null
[[ -L "${HOME}/.gitconfig" ]] || fail ".gitconfig is no longer a symlink"
cmp -s "${ROOT}/dotfiles/.gitconfig" "${TMP}/gitconfig.orig" || fail "repo .gitconfig changed"
[[ "$(identity name)" == "Test User" ]] || fail "name not visible"
[[ "$(identity email)" == "test@example.com" ]] || fail "email not visible"

out=$(setup </dev/null)
[[ "$out" != *"Enter your git"* ]] || fail "second run prompted again"
[[ "$(git config --file "${HOME}/.gitconfig.local" local.extra)" == "keep" ]] \
  || fail "extra key in .gitconfig.local was lost"

# Unmanaged ~/.gitconfig without the include
export HOME="${TMP}/unmanaged"
mkdir "$HOME"
git config --file "${HOME}/.gitconfig" core.editor vim

printf 'Test User\ntest@example.com\n' | setup >/dev/null
[[ "$(identity name)" == "Test User" ]] || fail "name not visible without include"
[[ "$(git config --global core.editor)" == "vim" ]] || fail "existing setting was lost"

echo "PASS: git identity setup"
