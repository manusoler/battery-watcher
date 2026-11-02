#!/bin/sh
set -eu

project_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
bin_dir="$HOME/.local/bin"
unit_dir="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"

mkdir -p "$bin_dir" "$unit_dir"
cp "$project_dir/battery-watcher" "$bin_dir/battery-watcher"
chmod 755 "$bin_dir/battery-watcher"
cp "$project_dir/systemd/battery-watcher.service" "$unit_dir/"
cp "$project_dir/systemd/battery-watcher.timer" "$unit_dir/"

systemctl --user daemon-reload
systemctl --user enable --now battery-watcher.timer

printf '%s\n' 'Battery Watcher activado. Se comprobará la batería cada minuto.'
