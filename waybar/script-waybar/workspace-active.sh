#!/bin/bash
ID=$1
ACTIVE=$(hyprctl activeworkspace -j | jq -r '.id')
if [ "$ACTIVE" == "$ID" ]; then
  echo "{\"text\":\" $ID \", \"class\":\"active\"}"
else
  echo "{\"text\":\" $ID \", \"class\":\"inactive\"}"
fi
