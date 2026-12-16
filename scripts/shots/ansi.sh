#!/bin/sh
# Preview in Ghostty, inside tmux or in :terminal. Uses only ANSI slots 0–15.
printf '\n'
stripe='\033[35m██ \033[95m██ \033[36m██\033[0m'
printf '      %b  ██████  ██      ██████   █████  ██  ██\n' "$stripe"
printf '     %b  ██      ██      ██      ██       ████        \033[1mGhostty\033[0m\n' "$stripe"
printf '    %b  █████   ██      █████   ██ ███    ██          \033[36mtmux\033[0m\n' "$stripe"
printf '   %b  ██      ██      ██      ██  ██    ██           \033[92mNeovim\033[0m\n' "$stripe"
printf '  %b  ██████  ██████  ██████   █████    ██\n\n' "$stripe"

printf '  %-8s' ''
for name in black red green yellow blue magenta cyan white; do
    printf '%-8s' "$name"
done
printf '\n  %-8s' 'normal'
for i in 0 1 2 3 4 5 6 7; do
    ink=30
    if [ "$i" = 0 ]; then ink=97; fi
    printf '\033[%s;4%sm  %02d   \033[0m ' "$ink" "$i" "$i"
done
printf '\n  %-8s' 'bright'
for i in 0 1 2 3 4 5 6 7; do
    printf '\033[30;10%sm  %02d   \033[0m ' "$i" "$((i + 8))"
done
printf '\n\n  \033[1mbold\033[0m  \033[3mitalic\033[0m  \033[4munderline\033[0m  \033[7mreverse\033[0m  \033[2mdim\033[0m\n'
