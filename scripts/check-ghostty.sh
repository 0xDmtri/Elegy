#!/bin/sh
# Resolve both themes in a disposable Ghostty config, not the user's.
set -eu

repo=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
ghostty=${GHOSTTY:-ghostty}
if ! command -v "$ghostty" >/dev/null && [ -z "${GHOSTTY:-}" ]; then
    ghostty=/Applications/Ghostty.app/Contents/MacOS/ghostty
fi
if ! command -v "$ghostty" >/dev/null; then
    echo 'Ghostty not found; set GHOSTTY to the path of the executable.' >&2
    exit 1
fi

root=$(mktemp -d "${TMPDIR:-/tmp}/elegy-ghostty.XXXXXX")
trap 'rm -rf "$root"' EXIT
trap 'exit 130' INT TERM
export HOME="$root" XDG_CONFIG_HOME="$root/config" XDG_CACHE_HOME="$root/cache" XDG_DATA_HOME="$root/data"
config=$XDG_CONFIG_HOME/ghostty
mkdir -p "$config/themes"

resolve() {
    printf '%s\n' "theme = $1" 'palette-generate = true' 'background-opacity = 0.8' > "$config/config"
    "$ghostty" +validate-config --config-file="$config/config"
    "$ghostty" +show-config --changes-only > "$root/effective"
    grep -Fqx 'background-opacity = 0.8' "$root/effective"
    grep -Fqx 'palette-generate = true' "$root/effective"
}

# Check every effective color. Parsing the config alone won't catch a theme
# name that falls back to a built-in default.
check_colors() {
    while IFS= read -r line; do
        case $line in ''|'#'*) continue ;; esac
        if ! grep -Fqx "$line" "$root/effective"; then
            echo "Ghostty did not resolve $1: $line" >&2
            exit 1
        fi
    done < "$config/themes/$1"
}

for name in 'Elegy' 'Elegy Day'; do
    cp "$repo/ghostty/$name" "$config/themes/$name"
    "$ghostty" +validate-config --config-file="$config/themes/$name"
    resolve "$name"
    check_colors "$name"
done

# The CLI may select either side. Require a complete match, not a mixture.
resolve 'light:Elegy Day,dark:Elegy'
grep -Fqx 'theme = light:Elegy Day,dark:Elegy' "$root/effective"
if grep -Fqx "$(grep '^background = ' "$config/themes/Elegy Day")" "$root/effective"; then
    check_colors 'Elegy Day'
else
    check_colors 'Elegy'
fi
echo 'elegy: Ghostty loaded Night, Day and the light/dark pair, preserving opacity and palette generation'
