#!/bin/bash

# found file
for i in {1..5};do
        if [ -f /sys/class/power_supply/BAT$i/capacity ];then
                gpath=/sys/class/power_supply/BAT$i/capacity; break
        fi
done

# send notification
while [ true ];do
	CAP=$(cat $gpath)
	if [[ $CAP -eq 95 ]] || [[ $CAP -eq 99 ]];then notify-send "Battery High ${CAP}%"
	elif [[ $CAP -le 15 ]];then notify-send "Battery Low ${CAP}%"
	fi
	echo "${CAP}%"
	sleep 120
done
