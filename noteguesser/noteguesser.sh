#!/bin/sh
printf '\033c\033]0;%s\a' noteguesser
base_path="$(dirname "$(realpath "$0")")"
"$base_path/noteguesser.x86_64" "$@"
