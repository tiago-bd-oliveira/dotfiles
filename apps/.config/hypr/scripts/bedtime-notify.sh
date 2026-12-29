#!/bin/bash

# Remind me to shut down the PC. Run by bedtime-notify.timer (22:30, 23:00, 23:30);
# bedtime-shutdown.timer powers off at midnight.
now=$(date +%s)
midnight=$(date -d 'tomorrow 00:00' +%s)
mins=$(( (midnight - now + 59) / 60 ))

notify-send -u normal -t 15000 -i system-shutdown -a "Bedtime" \
    "Time to turn off the PC" "Automatic shutdown at 00:00 — ${mins} min left"
