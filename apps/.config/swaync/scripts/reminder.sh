#!/usr/bin/env bash
# Reminders for the swaync control centre.
#
#   reminder.sh                 ask for when + message (rofi)
#   reminder.sh WHEN            ask only for the message
#   reminder.sh add WHEN MSG    schedule without prompting
#   reminder.sh list            show pending reminders; pick one to cancel
#   reminder.sh fire MSG        (internal) show the reminder notification
#
# WHEN is either a delay ("25", "25m", "1h30m", "in 2 hours" — a bare number is
# minutes) or a time ("14:30", "9am", "tomorrow 9:00", "fri 18:00"). A bare time
# that has already passed today means tomorrow.
#
# Each reminder is a transient systemd user timer (reminder-*.timer). They
# survive suspend (and fire on resume if missed) but not a reboot or logout.

self=$(readlink -f "$0")
rofi_cfg="$HOME/.config/rofi/custom-configs/wifi-bluetooth.rasi"
formats="Examples: 25m · 1h30m · 14:30 · 9am · tomorrow 9:00"

notify() { notify-send -a "Reminder" -i appointment-soon "$@"; }
die()    { notify -u low "Reminder not set" "$1"; exit 1; }

close_panel() { swaync-client -cp >/dev/null 2>&1 || true; }

rofi_prompt() {  # $1 prompt, $2 message, stdin = entries
    rofi -dmenu -i -p "$1" -mesg "$2" -config "$rofi_cfg"
}

# Print the epoch seconds WHEN refers to, or fail.
to_epoch() {
    local w now secs t
    w=$(tr '[:upper:]' '[:lower:]' <<<"$1" | sed -E 's/^[[:space:]]+|[[:space:]]+$//g; s/^(in|at)[[:space:]]+//')
    now=$(date +%s)
    [[ -z $w ]] && return 1

    # Bare number = minutes
    if [[ $w =~ ^[0-9]+$ ]]; then
        echo $(( now + w * 60 )); return
    fi

    # Delay: "1h30m", "90 min", "2 hours 5 minutes", "45s"
    if [[ $w =~ ^([0-9]+[[:space:]]*(d|days?|h|hrs?|hours?|m|mins?|minutes?|s|secs?|seconds?)[[:space:]]*)+$ ]]; then
        secs=$(systemd-analyze timespan "$w" 2>/dev/null | awk '/μs:/ {print int($2 / 1000000)}')
        [[ -n $secs && $secs -gt 0 ]] || return 1
        echo $(( now + secs )); return
    fi

    # Absolute time
    t=$(date -d "$w" +%s 2>/dev/null) || return 1
    if (( t <= now )); then
        # Just a clock time ("14:30", "9am") that already passed -> tomorrow
        if [[ $w =~ ^[0-9]{1,2}(:[0-9]{2})?[[:space:]]*(am|pm)?$ ]]; then
            t=$(date -d "tomorrow $w" +%s 2>/dev/null) || return 1
        else
            return 1
        fi
    fi
    echo "$t"
}

human_time() {  # epoch -> "14:30" today, else "Wed 26 Nov 09:00"
    if [[ $(date -d "@$1" +%F) == $(date +%F) ]]; then
        date -d "@$1" +%H:%M
    else
        date -d "@$1" '+%a %d %b %H:%M'
    fi
}

schedule() {  # $1 epoch, $2 message
    local unit="reminder-$(date +%s%N)"
    systemd-run --user --quiet --collect \
        --unit="$unit" \
        --description="$2" \
        --on-calendar="@$1" \
        --timer-property=AccuracySec=1s \
        --timer-property=RemainAfterElapse=no \
        -- "$self" fire "$2" ||
        die "systemd-run failed"
    notify -u low "Reminder set for $(human_time "$1")" "$2"
}

add() {  # $1 when, $2 message
    local epoch
    epoch=$(to_epoch "$1") || die "Couldn't understand \"$1\". $formats"
    schedule "$epoch" "${2:-Reminder}"
}

ask_message() {
    rofi_prompt "Remind me to" "Enter the reminder text" </dev/null
}

interactive() {  # optional $1 = preset when
    local when=$1 msg epoch
    close_panel
    if [[ -z $when ]]; then
        when=$(printf '%s\n' "5m" "15m" "30m" "1h" "2h" "tomorrow 9:00" |
            rofi_prompt "Remind in / at" "$formats") || exit 0
        [[ -z $when ]] && exit 0
    fi
    # Validate before asking for the message so a typo isn't discovered late
    epoch=$(to_epoch "$when") || die "Couldn't understand \"$when\". $formats"
    msg=$(ask_message) || exit 0
    schedule "$epoch" "${msg:-Reminder}"
}

# Lines: "<epoch>\t<unit>\t<message>", soonest first
pending() {
    local unit next desc
    systemctl --user list-units --plain --no-legend --type=timer 'reminder-*' 2>/dev/null |
        awk '{print $1}' |
        while read -r unit; do
            next=$(systemctl --user show "$unit" -p NextElapseUSecRealtime --value --timestamp=unix)
            next=${next#@}
            [[ $next =~ ^[0-9]+$ ]] || continue
            desc=$(systemctl --user show "${unit%.timer}.service" -p Description --value)
            printf '%s\t%s\t%s\n' "$next" "$unit" "$desc"
        done | sort -n
}

list() {
    local rows choice idx unit
    close_panel
    rows=$(pending)
    if [[ -z $rows ]]; then
        notify -u low "No pending reminders"; exit 0
    fi
    idx=$(cut -f1,3 <<<"$rows" | while IFS=$'\t' read -r t m; do
            printf '󰅖  %-18s %s\n' "$(human_time "$t")" "$m"
        done | rofi -dmenu -i -format i -p "Cancel reminder" \
                    -mesg "Select a reminder to cancel it" -config "$rofi_cfg") || exit 0
    [[ $idx =~ ^[0-9]+$ ]] || exit 0
    IFS=$'\t' read -r _ unit choice < <(sed -n "$((idx + 1))p" <<<"$rows")
    systemctl --user stop "$unit" && notify -u low "Reminder cancelled" "$choice"
}

fire() {  # $1 message
    local action
    action=$(notify -u critical -w \
        -A snooze5="Snooze 5 min" -A snooze15="Snooze 15 min" -A done="Done" \
        "Reminder" "$1")
    case $action in
        snooze5)  schedule $(( $(date +%s) + 300 ))  "$1" ;;
        snooze15) schedule $(( $(date +%s) + 900 ))  "$1" ;;
    esac
}

case $1 in
    "")     interactive ;;
    add)    add "$2" "$3" ;;
    list)   list ;;
    fire)   fire "$2" ;;
    *)      interactive "$1" ;;
esac
