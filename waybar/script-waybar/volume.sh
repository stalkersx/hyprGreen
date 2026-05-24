#!/bin/bash

VOL=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{print int($2*100)}')
NEW=$(zenity --scale --value=$VOL --min-value=0 --max-value=150 --text="" --title="volume")
[ -n "$NEW" ] && wpctl set-volume @DEFAULT_AUDIO_SINK@ ${NEW}%
