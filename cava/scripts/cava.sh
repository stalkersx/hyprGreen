#!/bin/bash
/usr/bin/cava -p ~/.config/cava/config_bar 2>/dev/null | while read -r line; do
  out=""
  IFS=';' read -ra vals <<< "$line"
  for v in "${vals[@]}"; do
    case $v in
      0) out+="<span color='#1a1a1a'>▁</span>" ;;
      1) out+="<span color='#39ff14'>▁</span>" ;;
      2) out+="<span color='#39ff14'>▂</span>" ;;
      3) out+="<span color='#aaff00'>▃</span>" ;;
      4) out+="<span color='#ffff00'>▄</span>" ;;
      5) out+="<span color='#ffaa00'>▅</span>" ;;
      6) out+="<span color='#ff5500'>▆</span>" ;;
      *) out+="<span color='#ff0000'>█</span>" ;;
    esac
  done
  echo "$out" 2>/dev/null || break
done
