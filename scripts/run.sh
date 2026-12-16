#!/bin/sh
# Runs a script of this directory in a headless Neovim that ignores the user's
# config and keeps its data, state and cache in a directory removed afterwards.
#   scripts/run.sh scripts/check.lua [args]
set -eu

sandbox=$(mktemp -d "${TMPDIR:-/tmp}/elegy.XXXXXX")
trap 'rm -rf "$sandbox"' EXIT
trap 'exit 130' INT TERM

# uv (which runs the screenshot renderer) keeps its own cache where it was.
export UV_CACHE_DIR="${UV_CACHE_DIR:-${XDG_CACHE_HOME:-$HOME/.cache}/uv}"
export UV_PYTHON_INSTALL_DIR="${UV_PYTHON_INSTALL_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/uv/python}"

export XDG_CONFIG_HOME="$sandbox/config"
export XDG_DATA_HOME="$sandbox/data"
export XDG_STATE_HOME="$sandbox/state"
export XDG_CACHE_HOME="$sandbox/cache"
export ELEGY_SANDBOX="$sandbox"
# Where the plugins, and the treesitter parsers and queries, that the harness
# loads live. They are only read.
export ELEGY_PLUGINS="${ELEGY_PLUGINS:-$HOME/.local/share/nvim/lazy}"
export ELEGY_SITE="${ELEGY_SITE:-$HOME/.local/share/nvim/site}"
# Git in the sandbox: no signing, hooks or identity from the user's config.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
export GIT_AUTHOR_NAME=Elegy GIT_AUTHOR_EMAIL=elegy@example.invalid
export GIT_COMMITTER_NAME=Elegy GIT_COMMITTER_EMAIL=elegy@example.invalid

"${NVIM:-nvim}" --clean --headless -l "$@"
