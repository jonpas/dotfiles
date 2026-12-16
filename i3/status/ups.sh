#!/bin/bash

# One upsc call per run: each call is a DNS lookup and a new connection to tyr's NUT server
vars="$(upsc cyberpower@tyr 2>/dev/null)"
get() { sed -n "s/^$1: //p" <<< "$vars"; }

load="$(get ups.load)"
battery="$(get battery.charge)"
upsstatus="$(get ups.status)"

ups=" "
state="Idle"

if [ -z "$load" ]; then
    ups+="N/A"
else
    ups+="${load}%"
    if [ -n "$battery" ] && [ "$battery" -lt 100 ]; then
        if [ "$battery" -ge 80 ]; then
            ups+="  $battery%"
        elif [ "$battery" -ge 60 ]; then
            ups+="  $battery%"
        elif [ "$battery" -ge 40 ]; then
            ups+="  $battery%"
        elif [ "$battery" -ge 20 ]; then
            ups+="  $battery%"
        else
            ups+="  $battery%"
        fi
    fi

    case " $upsstatus " in
        *" OB "*|*" LB "*) # on battery / low battery
            remaining="$(get battery.runtime)"
            ups+=" ($(( ${remaining:-0} / 60 ))m)"
            state="Critical"
            ;;
        *" RB "*|*" OVER "*|*" BYPASS "*) # replace battery / overload / bypass
            state="Warning"
            ;;
    esac
fi

if [ "${load:-0}" -ge 90 ]; then
    state="Critical"
fi

echo {\"state\": \"$state\", \"text\": \"$ups\"}
