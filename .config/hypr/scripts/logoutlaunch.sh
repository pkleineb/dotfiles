#!/usr/bin/env sh

# toggle
if pgrep -x wleave > /dev/null; then
    pkill -x wleave
    exit 0
fi

confDir="${XDG_CONFIG_HOME:-$HOME/.config}"
layout_template="$confDir/wleave/layout"
style_template="$confDir/wleave/style.css"

# focused monitor: height and scale
x_mon=$(hyprctl -j monitors | jq '.[] | select(.focused) | .width')
y_mon=$(hyprctl -j monitors | jq '.[] | select(.focused) | .height')
hypr_scale=$(hyprctl -j monitors | jq '.[] | select(.focused) | .scale')

wlColms=6
lw=$(awk -v w="$x_mon" -v s="$hypr_scale" 'BEGIN{printf "%d", w/s}')
lh=$(awk -v h="$y_mon" -v s="$hypr_scale" 'BEGIN{printf "%d", h/s}')

echo "$lw"
echo "$lh"

# button = 20% of screen height, gap = 2%
#
btn=$(( lh * 20 / 100 ))
export gap=$(( lh * 2 / 100 ))
export mgnV=$(( (lh - 2*btn - gap) / 2 ))
export mgnH=$(( (lw - 3*btn - 2*gap) / 2 ))
export iconSize=$(( btn * 40 / 100 ))
export iconSizeFocus=$(( btn * 45 / 100 ))
export iconSizeHover=$(( btn * 50 / 100 ))
export fntSize=$(( lh * 2 / 100 ))

# gtk light/dark
if gsettings get org.gnome.desktop.interface color-scheme 2>/dev/null | grep -q dark; then
    gtkMode=dark
else
    gtkMode=light
fi
case "$gtkMode" in
    dark) export BtnCol="white"; export WindBg="rgba(0,0,0,1)" ;;
    *)    export BtnCol="black"; export WindBg="rgba(255,255,255,1)" ;;
esac

export wbarTheme="theme"

# border radius
hypr_border=$(hyprctl -j getoption decoration:rounding | jq '.int')
hypr_border=${hypr_border:-0}
export active_rad=$(( hypr_border * 5 ))
export button_rad=$(( hypr_border * 8 ))

# render template to a real file, quoted everywhere
style=$(mktemp --suffix=.css)
trap 'rm -f "$style"' EXIT
envsubst < "$style_template" > "$style"

layout=$(mktemp --suffix=.css)
trap 'rm -f "$layout"' EXIT
envsubst < "$layout_template" > "$layout"

wleave -l "$layout" -C "$style"
