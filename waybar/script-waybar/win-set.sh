#!/bin/bash

if [[ $1 == "close" ]];then
	hyprctl dispatch 'hl.dsp.window.close()'
elif [[ $1 == "fullscreen" ]];then
	hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized" })'
elif [[ $1 == "floating" ]];then
	hyprctl dispatch 'hl.dsp.window.float({})'
else
	echo "! hyprctl command errors"
fi
