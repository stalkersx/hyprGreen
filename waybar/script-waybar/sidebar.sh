#!/bin/bash

# cari pid berjalan
PIDU=$(pgrep -f "waybar -c.*config.jsonc")
PIDS=$(pgrep -f "waybar -c.*sidebar.jsonc")

# hide bar utama
if [[ $1 == "hideU" ]];then
        kill -SIGUSR1 $PIDU
fi

# check pid waybar berjalan
[ -z "PIDU" ] || [ -z "$PIDS" ] && echo "! waybar not running..." && exit

# option
if [[ $1 == "show" ]];then
	kill -SIGUSR1 $PIDS #show
	kill -SIGUSR1 $PIDU #hide
elif [[ $1 == "hide" ]];then
	kill -SIGUSR1 $PIDU
	kill -SIGUSR1 $PIDS
else
	echo "usage: sidebar.sh [ show | kill ]"
fi
