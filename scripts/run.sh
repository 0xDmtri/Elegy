#!/bin/sh
# Runs a script of this directory in a headless Neovim that ignores the user's
# config and keeps its data, state and cache in a directory removed afterwards.
#   scripts/run.sh scripts/check.lua [args]
set -eu

ELEGY_ROOT=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
export ELEGY_ROOT
export LUA_PATH="$ELEGY_ROOT/scripts/?.lua;;"

sandbox=$(mktemp -d "${TMPDIR:-/tmp}/elegy.XXXXXX")
trap 'rm -rf "$sandbox"' EXIT
trap 'exit 130' INT TERM

# Resolve the read-only plugin and parser paths before isolating Neovim.
data=${XDG_DATA_HOME:-$HOME/.local/share}
nvim_data=$data/${NVIM_APPNAME:-nvim}
export ELEGY_PLUGINS="${ELEGY_PLUGINS:-$nvim_data/lazy}"
export ELEGY_SITE="${ELEGY_SITE:-$nvim_data/site}"
# Keep uv's shared renderer cache outside the disposable Neovim directory.
export UV_CACHE_DIR="${UV_CACHE_DIR:-${XDG_CACHE_HOME:-$HOME/.cache}/uv}"
export UV_PYTHON_INSTALL_DIR="${UV_PYTHON_INSTALL_DIR:-$data/uv/python}"

export XDG_CONFIG_HOME="$sandbox/config"
export XDG_DATA_HOME="$sandbox/data"
export XDG_STATE_HOME="$sandbox/state"
export XDG_CACHE_HOME="$sandbox/cache"
export ELEGY_SANDBOX="$sandbox"
export NVIM_LOG_FILE="$sandbox/nvim.log"
# Inside :terminal, NVIM contains the parent editor's socket address.
unset NVIM NVIM_LISTEN_ADDRESS NVIM_APPNAME

# The Git scene must never use the caller's working tree, index or hooks.
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR GIT_OBJECT_DIRECTORY \
    GIT_ALTERNATE_OBJECT_DIRECTORIES GIT_CONFIG GIT_CONFIG_COUNT GIT_CONFIG_PARAMETERS
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
export GIT_AUTHOR_NAME=Elegy GIT_AUTHOR_EMAIL=elegy@example.invalid
export GIT_COMMITTER_NAME=Elegy GIT_COMMITTER_EMAIL=elegy@example.invalid

"${NVIM_BIN:-nvim}" --clean --headless -l "$@"
