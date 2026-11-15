#!/usr/bin/env bash

set -o pipefail

REMIND="$HOME/.local/bin/remind"
MAX_LENGTH=40
DELAYS=(15min 30min 1h 2h 4h tomorrow+9h)

RED=0xfff7768e
SAPPHIRE=0xff7dcfff
MUTED=0xff565f89

DUE_ICON="󰂞"
WAITING_ICON="󰂚"
IDLE_ICON="󰂜"
ADD_ICON="󰐕"

ROW_STYLE=(icon.padding_left=10 label.padding_right=10)

ROWS_JQ='
  def wait_epoch: .wait | strptime("%Y%m%dT%H%M%SZ") | mktime;
  def is_due: .wait == null or wait_epoch <= now;

  sort_by(.wait)[]
  | if is_due then
      ["due", .uuid, .description]
    else
      ["waiting", .uuid, "\(wait_epoch | strflocaltime("%a %H:%M"))  \(.description)"]
    end
  | @tsv
'

truncate_label() {
  local label=$1

  if [ ${#label} -gt $MAX_LENGTH ]; then
    label="${label:0:$((MAX_LENGTH-3))}..."
  fi

  echo "$label"
}

render_label() {
  local rows=$1
  local due_count waiting_count label

  due_count=$(grep -c $'^due\t' <<<"$rows")
  waiting_count=$(grep -c $'^waiting\t' <<<"$rows")

  if [ "$due_count" -gt 0 ]; then
    label=$(truncate_label "$(grep -m1 $'^due\t' <<<"$rows" | cut -f3)")

    if [ "$due_count" -gt 1 ]; then
      label="$label (+$((due_count - 1)))"
    fi

    sketchybar --set "$NAME" icon="$DUE_ICON" icon.color=$RED label="$label" label.drawing=on
  elif [ "$waiting_count" -gt 0 ]; then
    sketchybar --set "$NAME" icon="$WAITING_ICON" icon.color=$SAPPHIRE label="$waiting_count waiting" label.drawing=on
  else
    sketchybar --set "$NAME" icon="$IDLE_ICON" icon.color=$MUTED label.drawing=off
  fi
}

render_popup() {
  local rows=$1
  local kind uuid label icon color
  local index=0
  local args=()

  while IFS=$'\t' read -r kind uuid label; do
    if [ -z "$kind" ]; then
      continue
    fi

    if [ "$kind" = due ]; then
      icon=$DUE_ICON
      color=$RED
    else
      icon=$WAITING_ICON
      color=$SAPPHIRE
    fi

    args+=(--add item "$NAME.row.$index" "popup.$NAME"
           --set "$NAME.row.$index" "${ROW_STYLE[@]}"
                 icon="$icon" icon.color="$color"
                 label="$(truncate_label "$label")"
                 click_script="'$REMIND' done $uuid; sketchybar --trigger reminders_changed")
    index=$((index + 1))
  done <<<"$rows"

  args+=(--add item "$NAME.row.add" "popup.$NAME"
         --set "$NAME.row.add" "${ROW_STYLE[@]}"
               icon="$ADD_ICON" icon.color=$SAPPHIRE
               label="Add reminder"
               click_script="sketchybar --set $NAME popup.drawing=off; '$0' add")

  sketchybar --remove "/$NAME\.row\..*/"
  sketchybar "${args[@]}"
}

render() {
  local rows

  if ! rows=$("$REMIND" export | jq -r "$ROWS_JQ"); then
    sketchybar --set "$NAME" icon="$IDLE_ICON" icon.color=$RED label="reminders unavailable" label.drawing=on
    return 1
  fi

  render_label "$rows"
  render_popup "$rows"
}

prompt_reminder() {
  local text when error

  text=$(osascript -e 'activate' \
                   -e 'text returned of (display dialog "Remind me to:" default answer "" with title "Reminder")') || return 0

  if [ -z "$text" ]; then
    return 0
  fi

  when=$(osascript -e 'on run argv' \
                   -e 'activate' \
                   -e 'choose from list argv with title "Reminder" with prompt "Show it in:" default items {"1h"}' \
                   -e 'end run' "${DELAYS[@]}") || return 0

  if [ "$when" = false ]; then
    return 0
  fi

  if ! error=$("$REMIND" "$when" "$text" 2>&1 >/dev/null); then
    osascript -e 'on run argv' \
              -e 'display alert "Reminder not saved" message (item 1 of argv)' \
              -e 'end run' "$error"
    return 1
  fi

  sketchybar --trigger reminders_changed
}

main() {
  if [ "${1:-}" = add ]; then
    prompt_reminder
    return
  fi

  case "$SENDER" in
    mouse.exited.global)
      sketchybar --set "$NAME" popup.drawing=off
      ;;
    *)
      render
      ;;
  esac
}

main "$@"
