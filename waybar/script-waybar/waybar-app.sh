#!/bin/bash

# path
dir_desktop=~/.config/waybar/waybar-app
dir_jsonc=~/.config/waybar/app.jsonc
dir_style=~/.config/waybar/style-app.css

# error notif
errors(){
  echo "! $1"; exit
}

# check file desktop
dirdesktopfile(){
  for f in $(ls $dir_desktop | cut -d '.' -f 1);do
    if [[ "$1" == "$f" ]];then errors "name <$1> already used"; fi
  done
}

# check path
check_path(){
  if [[ $1 == "-file" ]] && [ ! -f "$2" ];then errors "file <$2> tidak ditemukan"; exit
  elif [[ $1 == "-dir" ]] && [ ! -d "$2" ];then errors "folder <$2> tidak ditemukan"; exit
  fi
}

# fungsi help
help(){
  echo "
usage :
    waybar-tool [-parameter|-options] [value]

paramater :
-name		[app name]
-img		[path to app icon.png]
-cmd		[command for exec]

options :
-e		[nano edit launcher]
-l		[list launcher]
-d		[delete launcher]
-reload		[reload app menu]
"
exit
}

# check parameter
getdata(){
  if [[ $1 == "-name" ]] && [ "$2" ] && [ -z "$name" ];then name="$2"
  elif [[ $1 == "-img" ]];then
    if [[ $2 == "auto" ]] && [ -z "$img" ];then
      [ -z "$name" ] && errors "first using -name then something else." && exit
      img=$(find /usr/share/icons /usr/share/pixmaps -name "${name}*" | head -n1 2>/dev/null)
      [ -z "$img" ] && img=$2
    elif [ "$2" ] && [ -z "$img" ];then img="$2"; fi
  elif [[ $1 == "-cmd" ]] && [ "$2" ] && [ -z "$cmmd" ];then cmmd="$2"
  else
    help
  fi
}

# write file desktop
writedesktopfile(){
echo -e "[Desktop Entry]
Version=1.0
Type=Application
Name=$1
Comment=
Exec=$2
Icon=$3
Categories=
Terminal=true
StartupNotify=false
Path=
" > $dir_desktop/$1.desktop
}

# write file jsonc
write_jsonc(){
  # write head jsonc
  cat >> $dir_jsonc << OEM
{
        "group/menuApp": {
                "orientation": "horizontal",
                "drawer": {
                        "transition-duration": 500,
                        "transition-left-to-right": true
                },
                "modules": [
			"custom/app",
OEM
  for modul in $(ls $dir_desktop | grep ".desktop");do
    getmodul="$(cat $dir_desktop/$modul | grep Name | cut -d "=" -f 2)"
    getmodul=${getmodul// /}
    echo -e "\t\t\t\"custom/$getmodul\"," >> $dir_jsonc
  done
  cat >> $dir_jsonc << OEM
                ],
        },

        "custom/app": {
                "format": "",
		"on-click": "exec foot -H ~/.config/waybar/script-waybar/waybar-app.sh",
                "tooltip-format": "Applications"
        },

OEM

  # write head style
  cat >> $dir_style << OEM
/*font using*/
* {
        font-family: "JetBrainsMono Nerd Font", sans-serif;
        font-size: 13px;
}
/*bar*/
window#waybar {
        background: rgba(13, 13, 13, 0.1);
        color: #00ff00;
        border: none;
}
#custom-app {
        padding: 0 5px;
        color: #00ff00;
        font-size: 10px;
        background: transparent;
        border: none;
}
#menuApp {
        border: 2px solid #00ff00;
        border-left: none;
        border-right: none;
        padding: 3px;
        margin: 0;
}

/*tool style*/
OEM

  # while tool & style jsonc
  for filedesktop in $(ls $dir_desktop | grep ".desktop");do
    getname="$(cat $dir_desktop/$filedesktop | grep Name | cut -d '=' -f 2)"
    getcmmd="$(cat $dir_desktop/$filedesktop | grep Exec | cut -d '=' -f 2)"
    getname=${getname// /}
    getcmmd=${getcmmd//\"/\\\"}
    getimg="$(cat $dir_desktop/$filedesktop | grep Icon | cut -d '=' -f 2)"
    if [ ! "$(echo $getimg | grep -o / > /dev/null)" ];then
      [ ! -f "$getimg" ] && getimg=$(find /usr/share/icons /usr/share/pixmaps -name "${getimg}*" | head -n 1  2>/dev/null)
    fi
    [ -z "$getimg" ] && getimg=$(find /usr/share/icons /usr/share/pixmaps -name "${getname}*" | head -n 1  2>/dev/null)
    [ -z "$getimg" ] && echo "! tool <$getname> not found icon"
    echo $getname $getimg
    # write tool jsonc
    cat >> $dir_jsonc << OEM
	 "custom/$getname": {
                "format": " ",
                "on-click": "exec $getcmmd",
                "tooltip-format": "$getname"
        },

OEM

    # write style tool jsonc
    cat >> $dir_style << OEM
#custom-$getname {
        background-image: url("$getimg");
        background-position: center;
        background-repeat: no-repeat;
        background-size: contain;
	font-size: 10px;
        min-width: 10px;
        margin-left: 8px;
        margin-right: 5px;
}

OEM
  done
  echo "}" >> $dir_jsonc
  unset getname getimg getmodul getcmmd
}

# option flag
if [[ $1 == "-e" ]] && [ "$2" ] && [ -z "$3" ];then
  check_path -file "$dir_desktop/$2.desktop" && nano -l "$dir_desktop/$2.desktop"
elif [[ $1 == "-l" ]] && [ -z "$2" ];then
  echo "==== TOOL WAYBAR ===="
  for getfile in $(ls $dir_desktop);do
    echo $getfile | cut -d '.' -f 1
  done
elif [[ $1 == "-d" ]] && [ "$2" ] && [ -z "$3" ];then
  check_path -file "$dir_desktop/$2.desktop" && rm $dir_desktop/"$2.desktop"
elif [[ $1 == "-reload" ]] && [ -z "$2" ];then
  # check waybar running
  PIDWB=$(pgrep -f "waybar -c.*sidebar.jsonc")
  #[ -z "$PIDWB" ] && errors "waybar <config-sidebar.jsonc not running"
  # check directory empty
  ls $dir_desktop | grep ".desktop" >> /dev/null || ( errors "please create new tool"; exit )
  # check max file
  tonum=$(ls $dir_desktop | wc -l)
  [[ $tonum -ge 10 ]] && errors "you have create max 10"
  [ -f $dir_style ] && rm $dir_style
  [ -f $dir_jsonc ] && rm $dir_jsonc
  write_jsonc
  #kill -SIGKILL $PIDWB && waybar -c ~/.config/waybar/config-sidebar.jsonc -s ~/.config/waybar/style-tool.css &
  #bash ~/.config/waybar/script-waybar/sidebar.sh hideU
else
  # check variabel
  getdata "$1" "$2"
  getdata "$3" "$4"
  getdata "$5" "$6"

  # check flag
  dirdesktopfile $name
  check_path -file $img
  echo $img | grep -o ".png" >> /dev/null || echo $img | grep -o ".svg" >> /dev/null || errors "format <$img> is need .png" #check format image
  [[ "$(dirname $img)" == "." ]] && img="$(pwd)/$img"
  writedesktopfile "$name" "$cmmd" "$img"
fi
