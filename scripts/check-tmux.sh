#!/bin/sh
# Checks tmux/elegy.conf (Night) and tmux/elegy-day.conf (Day) against a real
# tmux: each by itself, then that they differ only in their palettes and that
# a running server switches between them, both ways.
#
#   sh scripts/check-tmux.sh
#
# It starts tmux servers of its own, in pairs, on sockets in a temporary
# directory, with -f /dev/null and that directory as HOME. One of a pair loads
# the theme. The other is the terminal the first is drawn on, so that what the
# theme really puts on the screen can be read back, colours included. Your own
# tmux server, its sessions and your dotfiles are never read or touched.

set -u

root=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
night_conf=$root/tmux/elegy.conf
day_conf=$root/tmux/elegy-day.conf

if ! command -v tmux >/dev/null 2>&1; then
    echo "elegy tmux: tmux isn't installed, so nothing was checked" >&2
    exit 1
fi
for conf in "$night_conf" "$day_conf"; do
    if [ ! -f "$conf" ]; then
        echo "elegy tmux: $conf is missing" >&2
        exit 1
    fi
done

tmp=$(mktemp -d /tmp/elegy-tmux.XXXXXX) || exit 1

# Nothing of the caller's tmux, shell or home reaches the two servers.
unset TMUX TMUX_PANE TMUX_TMPDIR
HOME=$tmp
SHELL=/bin/sh
TERM=xterm-256color
export HOME SHELL TERM

# theme: the server under test. term: the terminal it is drawn on. Each part
# of this script ($part: night, day, switch) has a pair of its own.
part=
theme() { tmux -u -S "$tmp/$part.theme" -f /dev/null "$@"; }
term() { tmux -u -S "$tmp/$part.term" -f /dev/null "$@"; }

stop_servers() {
    theme kill-server >/dev/null 2>&1
    term kill-server >/dev/null 2>&1
}
cleanup() {
    for part in night day switch; do
        stop_servers
    done
    rm -rf "$tmp"
}
trap cleanup EXIT
trap 'exit 130' INT TERM

passed=0
failed=0
current=

check() {
    current="$part: $1"
    current_failed=0
}
problem() {
    if [ "$current_failed" -eq 0 ]; then
        printf 'FAIL  %s\n' "$current"
    fi
    current_failed=1
    printf '        %s\n' "$*"
}
done_check() {
    if [ "$current_failed" -eq 0 ]; then
        passed=$((passed + 1))
    else
        failed=$((failed + 1))
    fi
}

# The colour of a palette role, as a theme file has it.
#   color <role> [<file>]
color() {
    sed -n "s/^%hidden elegy_$1=\"\\(#[0-9a-f]\\{6\\}\\)\"\$/\\1/p" "${2:-$conf}"
}

# Everything a server has that a theme could change.
options() {
    theme show-options -g
    theme show-options -gw
    theme show-options -s
    theme show-options -t elegy
    theme show-options -w -t elegy:one
    theme show-options -p -t elegy:one
}
rest() {
    echo "[hooks]"
    theme show-hooks -g
    theme show-hooks -gw
    echo "[keys]"
    theme list-keys
    echo "[environment]"
    theme show-environment -g
    echo "[sessions]"
    theme list-sessions -F '#{session_name} #{session_windows}'
    theme list-windows -a -F '#{session_name}:#{window_index} #{window_name} #{window_panes} #{window_layout}'
}

# The screen, a line per run of cells that share their colours:
#   <row> <fg> <bg> <bold|plain> [<text>]
screen() {
    term capture-pane -e -N -p -t term | awk '
        function emit() {
            if (text != "") printf "%d %s %s %s [%s]\n", NR, fg, bg, (bold ? "bold" : "plain"), text
            text = ""
        }
        function hex(r, g, b) { return sprintf("#%02x%02x%02x", r, g, b) }
        function sgr(params,    n, p, i, nfg, nbg, nbold) {
            nfg = fg; nbg = bg; nbold = bold
            if (params == "") params = "0"
            n = split(params, p, ";")
            for (i = 1; i <= n; i++) {
                if (p[i] == 0) { nfg = "-"; nbg = "-"; nbold = 0 }
                else if (p[i] == 1) nbold = 1
                else if (p[i] == 22) nbold = 0
                else if (p[i] == 39) nfg = "-"
                else if (p[i] == 49) nbg = "-"
                else if (p[i] == 38 && p[i + 1] == 2) { nfg = hex(p[i + 2], p[i + 3], p[i + 4]); i += 4 }
                else if (p[i] == 48 && p[i + 1] == 2) { nbg = hex(p[i + 2], p[i + 3], p[i + 4]); i += 4 }
                else if (p[i] == 38 && p[i + 1] == 5) { nfg = "indexed"; i += 2 }
                else if (p[i] == 48 && p[i + 1] == 5) { nbg = "indexed"; i += 2 }
                else if (p[i] >= 30 && p[i] <= 37 || p[i] >= 90 && p[i] <= 97) nfg = "ansi"
                else if (p[i] >= 40 && p[i] <= 47 || p[i] >= 100 && p[i] <= 107) nbg = "ansi"
            }
            if (nfg != fg || nbg != bg || nbold != bold) emit()
            fg = nfg; bg = nbg; bold = nbold
        }
        BEGIN { fg = "-"; bg = "-"; bold = 0; text = "" }
        {
            line = $0
            while ((at = index(line, "\033[")) > 0) {
                text = text substr(line, 1, at - 1)
                line = substr(line, at + 2)
                end = match(line, /[@-~]/)
                if (end == 0) break
                if (substr(line, end, 1) == "m") sgr(substr(line, 1, end - 1))
                line = substr(line, end + 1)
            }
            text = text line
            emit()
        }'
}

# The plain text of the status line, which is the last row.
status_line() {
    term capture-pane -N -p -t term | tail -n 1
}

# Waits until `screen` has (or, with "no", hasn't) a line matching the pattern,
# and has stopped changing: a screen read halfway through a redraw doesn't count.
wait_for() {
    want=0
    if [ "$1" = no ]; then
        want=1
        shift
    fi
    tries=0
    : >"$tmp/screen"
    while [ "$tries" -lt 60 ]; do
        cp "$tmp/screen" "$tmp/screen.last"
        screen >"$tmp/screen"
        grep -Eq -- "$1" "$tmp/screen"
        if [ "$?" -eq "$want" ] && cmp -s "$tmp/screen" "$tmp/screen.last"; then
            return 0
        fi
        tries=$((tries + 1))
        sleep 0.1
    done
    grep -Eq -- "$1" "$tmp/screen"
    [ "$?" -eq "$want" ]
}

# A run of the screen with these colours whose text has this in it.
#   drawn <fg> <bg> <bold|plain> <text> [<what it is>]
drawn() {
    if ! awk -v fg="$1" -v bg="$2" -v weight="$3" -v text="$4" '
        $2 == fg && $3 == bg && $4 == weight {
            run = $0
            sub(/^[^[]*\[/, "", run)
            if (index(run, text) > 0) found = 1
        }
        END { exit(found ? 0 : 1) }' "$tmp/screen"; then
        problem "${5:-\"$4\"} isn't drawn $3 in $1 on $2"
        return 1
    fi
}

dump_screen() {
    sed 's/^/          /' "$tmp/screen"
}

# Starts the terminal: a second tmux, whose pane holds a client of the theme's
# server. Sets $client once it has attached.
attach() {
    term new-session -d -s term -x 100 -y 10 \
        "unset TMUX TMUX_PANE; exec tmux -u -T RGB -S '$tmp/$part.theme' -f /dev/null attach-session -t elegy" || exit 1
    client=
    tries=0
    while [ -z "$client" ] && [ "$tries" -lt 50 ]; do
        client=$(theme list-clients -F '#{client_name}' 2>/dev/null | sed -n 1p)
        tries=$((tries + 1))
        [ -n "$client" ] || sleep 0.1
    done
    if [ -z "$client" ]; then
        echo "elegy tmux: the test client never attached" >&2
        exit 1
    fi
}

# A session to theme: two windows, the first with two lines to search in.
start() {
    theme new-session -d -s elegy -n one -x 100 -y 10 \
        "printf 'alpha beta\nalpha gamma\n'; exec sleep 600" || exit 1
    theme new-window -d -t elegy: -n two 'exec cat' || exit 1
}

# ==============================================================================
# One theme file, by itself.
#   suite <night|day> <file>

suite() {
    part=$1
    conf=$2

    for role in bg_base bg_surface bg_float bg_cursorline bg_selection border fg fg_dim fg_muted \
        comment keyword func error warn; do
        value=$(color "$role")
        if [ -z "$value" ]; then
            echo "elegy tmux: $conf has no colour for $role" >&2
            exit 1
        fi
        eval "$role=\$value"
    done

    # ------------------------------------------------------------------------------
    # The file itself

    # Everything it may set: styles, colours, and the status line's formats.
    allowed='^(status-(left|right)(-length)?|window-status-(current-)?format|window-status-separator|fill-character|[a-z-]+-style|[a-z-]+-colour)$'

    check "the file only defines its palette and sets styles and status formats"
    line_number=0
    while IFS= read -r line || [ -n "$line" ]; do
        line_number=$((line_number + 1))
        case $line in
        '' | '#'*) continue ;;
        *'\') problem "line $line_number continues onto the next" ;;
        esac
        case $line in
        *'#('*) problem "line $line_number runs a shell command: $line" ;;
        esac
        if printf '%s\n' "$line" | grep -Eq '^%hidden elegy_[a-z_]+="#[0-9a-f]{6}"$'; then
            continue
        fi
        # The one condition: an option that only tmux 3.8 and later understand.
        if [ "$line" = '%if "#{m/r:^(3[.]([89]|[1-9][0-9])|[4-9]|[1-9][0-9]),#{version}}"' ] || [ "$line" = '%endif' ]; then
            continue
        fi
        if printf '%s\n' "$line" | grep -Eq '^set -gq? [a-z-]+ ("[^"]*"|[0-9]+)$'; then
            option=$(printf '%s\n' "$line" | sed 's/^set -gq* \([a-z-]*\) .*$/\1/')
            if ! printf '%s\n' "$option" | grep -Eq "$allowed"; then
                problem "line $line_number sets $option, which is neither a style nor a status format"
            fi
            continue
        fi
        problem "line $line_number is neither a colour nor a set -g: $line"
    done <"$conf"
    done_check

    check "every colour it defines is used, and every colour it uses is defined"
    defined=$(sed -n 's/^%hidden \(elegy_[a-z_]*\)=.*$/\1/p' "$conf" | sort)
    used=$(grep -v '^#' "$conf" | grep -o '\${elegy_[a-z_]*}' | tr -d '${}' | sort -u)
    [ -z "$(printf '%s\n' "$defined" | uniq -d)" ] || problem "defined twice: $(printf '%s\n' "$defined" | uniq -d)"
    for name in $defined; do
        printf '%s\n' "$used" | grep -qx "$name" || problem "$name is defined and never used"
    done
    for name in $used; do
        # tmux would put nothing in its place, without a word.
        printf '%s\n' "$defined" | grep -qx "$name" || problem "$name is used and never defined"
    done
    if grep -v '^#' "$conf" | grep -v '^%hidden ' | grep -Eq '#[0-9a-fA-F]{6}'; then
        problem "a colour is written out below the palette"
    fi
    done_check

    # ------------------------------------------------------------------------------
    # Loading it

    start

    options >"$tmp/options.before"
    rest >"$tmp/rest.before"

    check "source-file loads it without a message"
    output=$(theme source-file "$conf" 2>&1)
    status=$?
    [ "$status" -eq 0 ] || problem "source-file exited with $status"
    [ -z "$output" ] || problem "it said: $output"
    messages=$(theme show-messages 2>/dev/null | grep -i "elegy.conf" | grep -v "source-file" || true)
    [ -z "$messages" ] || problem "the server logged: $messages"
    done_check

    options >"$tmp/options.once"
    rest >"$tmp/rest.once"

    check "loading it a second time changes nothing"
    output=$(theme source-file "$conf" 2>&1)
    [ -z "$output" ] || problem "it said: $output"
    options >"$tmp/options.twice"
    rest >"$tmp/rest.twice"
    if ! cmp -s "$tmp/options.once" "$tmp/options.twice"; then
        problem "the options differ:"
        diff "$tmp/options.once" "$tmp/options.twice" | sed 's/^/          /'
    fi
    cmp -s "$tmp/rest.once" "$tmp/rest.twice" || problem "keys, hooks, environment or windows differ"
    done_check

    check "it changes styles and status formats, and nothing else"
    if ! cmp -s "$tmp/rest.before" "$tmp/rest.once"; then
        problem "keys, hooks, the environment or the windows changed:"
        diff "$tmp/rest.before" "$tmp/rest.once" | sed 's/^/          /'
    fi
    changed=$(diff "$tmp/options.before" "$tmp/options.once" | sed -n 's/^[<>] \([^ ]*\).*$/\1/p' | sort -u)
    [ -n "$changed" ] || problem "no option changed at all"
    for option in $changed; do
        printf '%s\n' "$option" | grep -Eq "$allowed" || problem "$option changed"
    done
    # Every option the file names took a value: a mistyped one, set with -q, would not.
    for option in $(sed -n 's/^set -gq* \([a-z-]*\) .*$/\1/p' "$conf"); do
        grep -q "^$option " "$tmp/options.once" || problem "$option isn't an option of this tmux"
    done
    if theme show-environment -g | grep -q '^elegy_'; then
        problem "the palette is in the environment panes are started with"
    fi
    done_check

    check "none of tmux's own theme colours is left in a style"
    left=$(grep -E 'theme(black|white|lightgrey|darkgrey|green|yellow|red|blue|cyan|magenta)' "$tmp/options.once" |
        grep -Ev '^(dark|light)-theme-' | sed 's/ .*$//')
    for option in $left; do
        problem "$option still uses one"
    done
    done_check

    check "panes keep the terminal's background; the modes, the clock and the pane numbers have their colours"
    for option in window-style window-active-style; do
        value=$(theme show-options -gwv "$option")
        [ "$value" = default ] || problem "$option is $value"
    done
    value=$(theme show-options -gwv mode-style)
    [ "$value" = "fg=$fg,bg=$bg_selection" ] || problem "mode-style is $value"
    value=$(theme show-options -gwv clock-mode-colour)
    [ "$value" = "$func" ] || problem "clock-mode-colour is $value"
    value=$(theme show-options -gwv display-panes-active-colour)
    [ "$value" = "$func" ] || problem "display-panes-active-colour is $value"
    value=$(theme show-options -gwv display-panes-colour)
    [ "$value" = "$fg_muted" ] || problem "display-panes-colour is $value"
    done_check

    # ------------------------------------------------------------------------------
    # What it draws. The theme's server gets a client: a second tmux, whose pane is
    # the terminal. Reading that pane back gives the screen as it was drawn.

    attach

    host=$(theme display-message -p -t elegy '#{=20:host_short}')
    bar='^10 '

    check "the status line: session badge, window list, host and time"
    if wait_for "$bar.*\\[ elegy \\]"; then
        line=$(status_line)
        printf '%s\n' "$line" | grep -Eq "^ elegy   0 one  1 two +$host  [0-2][0-9]:[0-5][0-9] \$" ||
            problem "it reads: $line"
        [ "${#line}" -eq 100 ] || problem "it is ${#line} columns wide, not 100"
        drawn "$bg_base" "$keyword" bold " elegy " "the session badge"
        drawn "$func" "$bg_cursorline" bold " 0 one " "the current window"
        drawn "$fg_muted" "$bg_surface" plain " 1 two" "the other window"
        drawn "$fg_muted" "$bg_surface" plain "$host" "the host"
        drawn "$fg_dim" "$bg_surface" plain ":" "the time"
        # A flat bar: every cell of it is on bg_surface, the two chips apart.
        odd=$(grep -E "$bar" "$tmp/screen" | awk -v a="$bg_surface" -v b="$keyword" -v c="$bg_cursorline" \
            '$3 != a && $3 != b && $3 != c')
        [ -z "$odd" ] || problem "part of the bar has another background: $odd"
        wide=$line
    else
        problem "the status line never appeared"
        dump_screen
        wide=
    fi
    done_check

    check "the prefix: the badge turns to warn and PREFIX shows, without moving the windows"
    term send-keys -t term C-b
    if wait_for "$bar.*PREFIX"; then
        drawn "$bg_base" "$warn" bold " elegy " "the session badge"
        drawn "$warn" "$bg_surface" bold "PREFIX"
        line=$(status_line)
        [ "$(printf '%s\n' "$line" | cut -c1-40)" = "$(printf '%s\n' "$wide" | cut -c1-40)" ] ||
            problem "the left of the bar moved: $line"
        [ "${line#"${line%???????????????}"}" = "${wide#"${wide%???????????????}"}" ] ||
            problem "the right of the bar moved: $line"
    else
        problem "PREFIX never appeared"
        dump_screen
    fi
    theme switch-client -c "$client" -T root
    theme refresh-client -S -t "$client"
    wait_for no "$bar.*PREFIX" || problem "PREFIX stayed after the prefix was let go"
    done_check

    check "a narrow client: the host is left out, the time stays"
    term resize-window -t term -x 60 -y 10
    if wait_for no "$bar.*$host"; then
        line=$(status_line)
        printf '%s\n' "$line" | grep -Eq "^ elegy   0 one  1 two +[0-2][0-9]:[0-5][0-9] \$" ||
            problem "it reads: $line"
        [ "${#line}" -eq 60 ] || problem "it is ${#line} columns wide, not 60"
    else
        problem "the host is still there at 60 columns"
        dump_screen
    fi
    term resize-window -t term -x 100 -y 10
    wait_for "$bar.*$host" || problem "the host didn't come back at 100 columns"
    done_check

    check "pane borders: func for the active pane, the border colour for the other"
    theme split-window -h -t elegy:one 'exec sleep 600'
    if wait_for "^[1-9] $func - "; then
        grep -Eq "^[1-9] $border - " "$tmp/screen" || problem "nothing above the bar is drawn in the border colour"
        # Only the two halves of the divider are coloured there.
        odd=$(grep -Ev "$bar" "$tmp/screen" | awk -v a="$func" -v b="$border" '$2 != "-" && $2 != a && $2 != b')
        [ -z "$odd" ] || problem "something else is coloured: $odd"
    else
        problem "no border is drawn in func"
        dump_screen
    fi
    done_check

    check "a zoomed window shows Z"
    theme resize-pane -Z -t elegy:one
    if wait_for "$bar.*Z"; then
        drawn "$keyword" "$bg_cursorline" bold "Z"
        printf '%s\n' "$(status_line)" | grep -q "^ elegy   0 one Z  1 two " || problem "it reads: $(status_line)"
    else
        problem "Z never appeared"
        dump_screen
    fi
    done_check

    check "sync and copy mode remain visible together while zoomed"
    theme set-option -w -t elegy:one synchronize-panes on
    theme copy-mode -t elegy:one
    if wait_for "$bar.*COPY"; then
        drawn "$error" "$bg_surface" bold "SYNC"
        drawn "$func" "$bg_surface" bold "COPY"
        drawn "$keyword" "$bg_cursorline" bold "Z"
    else
        problem "copy mode isn't indicated"
        dump_screen
    fi
    theme send-keys -t elegy:one -X cancel
    wait_for no "$bar.*COPY" || problem "COPY stayed after exiting copy mode"
    drawn "$error" "$bg_surface" bold "SYNC"
    theme set-option -w -t elegy:one synchronize-panes off
    wait_for no "$bar.*SYNC" || problem "SYNC stayed after disabling synchronization"
    theme resize-pane -Z -t elegy:one
    theme kill-pane -t elegy:one.1
    wait_for no "$bar.*Z" || problem "Z stayed after unzooming"
    done_check

    check "copy mode: the selection is fg on bg_selection, search matches use warn"
    theme copy-mode -t elegy:one
    theme send-keys -t elegy:one -X history-top
    theme send-keys -t elegy:one -X start-of-line
    theme send-keys -t elegy:one -X begin-selection
    theme send-keys -t elegy:one -X end-of-line
    if wait_for "^1 $fg $bg_selection plain \\[alpha beta"; then
        drawn "$fg" "$bg_selection" plain "/0]" "the position indicator"
    else
        problem "the selection isn't drawn in fg on bg_selection"
        dump_screen
    fi
    theme send-keys -t elegy:one -X clear-selection
    theme send-keys -t elegy:one -X history-top
    theme send-keys -t elegy:one -X search-forward alpha
    if wait_for "^[12] $bg_base $warn plain \\[alpha\\]"; then
        drawn "$warn" "$bg_cursorline" plain "alpha" "another match"
    else
        problem "the current match isn't drawn in bg_base on warn"
        dump_screen
    fi
    theme send-keys -t elegy:one -X cancel
    wait_for no "^[12] [^ ]+ $warn " || problem "copy mode didn't end"
    done_check

    check "a message fills the line in fg on bg_selection"
    theme display-message -c "$client" -d 1500 'Elegy says hello'
    if wait_for "$bar$fg $bg_selection plain \\[Elegy says hello"; then
        odd=$(grep -E "$bar" "$tmp/screen" | awk -v a="$bg_selection" '$3 != a')
        [ -z "$odd" ] || problem "the line isn't filled: $odd"
    else
        problem "the message isn't drawn in fg on bg_selection"
        dump_screen
    fi
    wait_for "$bar.*\\[ elegy \\]" || problem "the status line didn't come back"
    done_check

    check "a menu is a float: bg_float, a title that reads, the selected item on bg_selection"
    theme display-menu -c "$client" -T Elegy -x 4 -y 6 First f '' Second s ''
    if wait_for "$fg $bg_float plain \\[.*Second"; then
        # The title is written in the border's style: comment, which is text, not border.
        drawn "$comment" "$bg_float" plain "Elegy" "the menu's title and border"
        drawn "$fg" "$bg_selection" plain "First" "the selected item"
        term send-keys -t term Down
        wait_for "$fg $bg_selection plain \\[.*Second" || problem "the selection didn't move to the second item"
    else
        problem "the menu isn't drawn in fg on bg_float"
        dump_screen
    fi
    term send-keys -t term q
    wait_for no "$bg_float" || problem "the menu didn't close"
    done_check

    check "a popup is a float: bg_float inside a border, with a title that reads"
    theme display-popup -c "$client" -T ' scratch ' -x 4 -y 8 -w 30 -h 5 -E "printf 'in a popup'; exec sleep 30" &
    if wait_for "$fg $bg_float plain \\[in a popup"; then
        drawn "$comment" "$bg_float" plain "scratch" "the popup's title and border"
    else
        problem "the popup isn't drawn in fg on bg_float"
        dump_screen
    fi
    theme display-popup -C -c "$client"
    wait_for no "$bg_float" || problem "the popup didn't close"
    wait
    done_check

    check "activity and a bell in another window: # in warn, ! in bold error"
    theme set-option -g monitor-activity on
    theme send-keys -t elegy:two 'something happened' Enter
    if wait_for "$bar.*two #"; then
        drawn "$warn" "$bg_surface" plain " 1 two #" "the window with activity"
    else
        problem "# never appeared"
        dump_screen
    fi
    theme send-keys -t elegy:two C-g Enter
    if wait_for "$bar.*two !"; then
        drawn "$error" "$bg_surface" bold " 1 two !" "the window with a bell"
    else
        problem "! never appeared"
        dump_screen
    fi
    done_check

    # What this file alone set, to compare the switch against.
    cp "$tmp/options.once" "$tmp/options.$part"
    stop_servers
}

suite night "$night_conf"
suite day "$day_conf"

# ==============================================================================
# The two files together.

part=pair

check "Day and Night are the same file below the palette, with the same roles"
for conf in "$night_conf" "$day_conf"; do
    sed -n '/^# -\{10,\}$/,$p' "$conf" >"$tmp/styles.$(basename "$conf")"
    sed -n 's/^%hidden \(elegy_[a-z_]*\)=.*$/\1/p' "$conf" >"$tmp/roles.$(basename "$conf")"
    [ -s "$tmp/styles.$(basename "$conf")" ] || problem "$(basename "$conf") has no styles below its palette"
done
if ! cmp -s "$tmp/styles.elegy.conf" "$tmp/styles.elegy-day.conf"; then
    problem "the styles differ:"
    diff "$tmp/styles.elegy.conf" "$tmp/styles.elegy-day.conf" | sed 's/^/          /'
fi
if ! cmp -s "$tmp/roles.elegy.conf" "$tmp/roles.elegy-day.conf"; then
    problem "the palettes don't declare the same roles in the same order"
fi
for role in $(cat "$tmp/roles.elegy.conf"); do
    role=${role#elegy_}
    [ "$(color "$role" "$night_conf")" != "$(color "$role" "$day_conf")" ] || problem "$role is the same colour in both"
done
done_check

# A running server, with a client attached, goes from one to the other and back.
part=switch
start
attach
bar='^10 '

# The badge of the status line, in the colours of a file.
badge() {
    wait_for "$bar$(color bg_base "$1") $(color keyword "$1") bold \\[ elegy \\]"
}

check "Night, then Day: the screen and every option are Day's"
theme source-file "$night_conf"
badge "$night_conf" || problem "Night's badge never appeared"
theme source-file "$day_conf"
if badge "$day_conf"; then
    conf=$day_conf
    drawn "$(color func)" "$(color bg_cursorline)" bold " 0 one " "the current window"
    odd=$(grep -E "$bar" "$tmp/screen" | awk -v a="$(color bg_surface)" -v b="$(color keyword)" -v c="$(color bg_cursorline)" \
        '$3 != a && $3 != b && $3 != c')
    [ -z "$odd" ] || problem "part of the bar kept another background: $odd"
else
    problem "Day's badge never appeared"
    dump_screen
fi
options >"$tmp/options.switched"
if ! cmp -s "$tmp/options.day" "$tmp/options.switched"; then
    problem "the options aren't the ones Day alone sets:"
    diff "$tmp/options.day" "$tmp/options.switched" | sed 's/^/          /'
fi
done_check

check "and back to Night: the screen and every option are Night's"
theme source-file "$night_conf"
if badge "$night_conf"; then
    conf=$night_conf
    drawn "$(color func)" "$(color bg_cursorline)" bold " 0 one " "the current window"
else
    problem "Night's badge never came back"
    dump_screen
fi
options >"$tmp/options.switched"
if ! cmp -s "$tmp/options.night" "$tmp/options.switched"; then
    problem "the options aren't the ones Night alone sets:"
    diff "$tmp/options.night" "$tmp/options.switched" | sed 's/^/          /'
fi
done_check

check "the palette of neither file reaches the environment of a pane"
if theme show-environment -g | grep -q '^elegy_'; then
    problem "the palette is in the environment panes are started with"
fi
done_check
stop_servers

# ------------------------------------------------------------------------------

version=$(tmux -V)
printf 'elegy tmux: %d checks passed, %d failed (%s)\n' "$passed" "$failed" "$version"
[ "$failed" -eq 0 ]
