#!/bin/bash

# name cpu gpu
nama_cpu=TCPU
cpu_zone=$(grep -l "$nama_cpu" /sys/class/thermal/thermal_zone*/type)
cpu_temp=$(cat ${cpu_zone%/*}/temp)
cpu=${cpu_temp%???}
if [[ $cpu -gt 85 ]];then c=critical
elif [[ $cpu -gt 60 ]];then c=warning
fi
echo "{\"text\":\"\",\"class\":\"$c\",\"tooltip\":\"Suhu Cpu: ${cpu}℃ \"}"
