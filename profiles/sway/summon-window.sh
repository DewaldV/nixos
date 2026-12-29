# Keep the ID and label from the same snapshot, even if windows come and go.
windows=$(swaymsg -r -t get_tree | jq -c '[
  .. | objects | select(.type == "workspace" and .name != "__i3_scratch")
  | .name as $workspace
  | .. | objects | select(.shell != null)
  | (.app_id // .window_properties.class // "unknown") as $app
  | {id, label: ("[\($workspace)] \($app) — \(.name // "")" | gsub("[[:cntrl:]]"; " "))}
]')

[[ "$windows" != "[]" ]] || exit 0

index=$(
  jq -r '.[].label' <<< "$windows" |
    fuzzel --dmenu --index --only-match --width=70 --prompt="Summon window: "
) || exit 0

[[ "$index" =~ ^[0-9]+$ ]] || exit 0
id=$(jq -r --argjson index "$index" '.[$index].id' <<< "$windows")
[[ "$id" =~ ^[0-9]+$ ]] || exit 0

swaymsg -q "[con_id=$id] move --no-auto-back-and-forth container to workspace current, focus"
