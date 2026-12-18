#!/usr/bin/env sh

if [ -z "$XDG_PICTURES_DIR" ]; then
    XDG_PICTURES_DIR="$HOME/Pictures"
fi

ScrDir=$(dirname "$(realpath "$0")")
source "$ScrDir/globalcontrol.sh"

save_dir="${2:-$XDG_PICTURES_DIR/Screenshots}"
save_file=$(date +'%y%m%d_%Hh%Mm%Ss_screenshot.png')
temp_screenshot=$(mktemp --suffix=.png)
freeze_pid=""

mkdir -p "$save_dir"

cleanup() {
    [ -n "$freeze_pid" ] && kill "$freeze_pid" 2>/dev/null
    rm -f "$temp_screenshot"
}
trap cleanup EXIT

print_error() {
    cat << "EOF"
    ./screenshot.sh <action>
    ...valid actions are...
        p : snip screen
        f : snip screen (frozen)
EOF
    exit 1
}

case $1 in
p)  # pick an output
    geom=$(slurp -o -c '#ff0000ff') || exit 1
    ;;
f)  # frozen screen: click a window / monitor, or drag an area
    wayfreeze &
    freeze_pid=$!
    sleep 0.2   # give wayfreeze time to grab the screen

    # Monitors first (whole-screen click), then windows on visible workspaces
    geom=$(
        {
            hyprctl monitors -j | jq -r '.[] |
                "\(.x),\(.y) \((.width / .scale) | floor)x\((.height / .scale) | floor)"'

            hyprctl clients -j | jq -r \
                --argjson ws "$(hyprctl monitors -j | jq 'map(.activeWorkspace.id)')" \
                '.[] | select(.mapped and (.hidden | not))
                     | select(.workspace.id as $w | $ws | index($w))
                     | "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"'
        } | slurp -c '#ff0000ff'
    ) || exit 1
    ;;
*)  print_error ;;
esac

# Capture while still frozen, then release the freeze before opening satty
grim -g "$geom" "$temp_screenshot" || exit 1

if [ -n "$freeze_pid" ]; then
    kill "$freeze_pid" 2>/dev/null
    freeze_pid=""
fi

magick "$temp_screenshot" -shave 1x2 - |
GDK_BACKEND=x11 satty --filename - \
    --output-filename "$save_dir/$save_file" \
    --annotation-size-factor 0.5 \
    --early-exit \
    --copy-command wl-copy

if [ -f "$save_dir/$save_file" ]; then
    dunstify -a "screenshot" -i "$save_dir/$save_file" -r 91190 -t 2200 \
        "Screenshot saved" "$save_dir"
fi
