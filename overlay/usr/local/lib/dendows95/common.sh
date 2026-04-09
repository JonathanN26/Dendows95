#!/usr/bin/env bash
set -euo pipefail

msg_info() {
  local title="$1"
  local text="$2"
  if command -v zenity >/dev/null 2>&1; then
    zenity --info --title "$title" --width=420 --no-wrap --text "$text"
  else
    xmessage -center "$title\n\n$text"
  fi
}

msg_error() {
  local title="$1"
  local text="$2"
  if command -v zenity >/dev/null 2>&1; then
    zenity --error --title "$title" --width=420 --no-wrap --text "$text"
  else
    xmessage -center "$title\n\n$text"
  fi
}

msg_question() {
  local title="$1"
  local text="$2"
  if command -v zenity >/dev/null 2>&1; then
    zenity --question --title "$title" --width=420 --no-wrap --text "$text"
  else
    xmessage -buttons Yes:0,No:1 -default Yes -center "$title\n\n$text"
  fi
}

entry_prompt() {
  local title="$1"
  local text="$2"
  local preset="${3:-}"
  if command -v zenity >/dev/null 2>&1; then
    zenity --entry --title "$title" --width=460 --text "$text" --entry-text "$preset"
  else
    printf '%s\n' "$preset"
  fi
}

launch_terminal() {
  local title="$1"
  shift
  exec xterm -fa 'Liberation Mono' -fs 10 -bg black -fg '#c0c0c0' -title "$title" -e "$@"
}

command_exists() {
  command -v "$1" >/dev/null 2>&1
}
