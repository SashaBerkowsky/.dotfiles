#!/usr/bin/env bash
# Screen sharing helpers for the quickshell ScreenShare service.
#   share-window.sh window   print the Hyprland address of the window receiving
#                           the screen share (e.g. the browser running Meet),
#                           or nothing if it can't be found
# xdg-desktop-portal-hyprland publishes each cast as an "xdg-desktop-portal-hyprland"
# PipeWire node; the app watching it is on the other end of that node's links.
set -euo pipefail

here=$(dirname "$0")

# pid, name and binary of every app linked to a cast node
mapfile -t consumers < <(pw-dump | jq -r '
  (map(select(.type == "PipeWire:Interface:Node")) | INDEX(.id)) as $nodes
  | (map(select(.type == "PipeWire:Interface:Client")) | INDEX(.id)) as $clients
  | [ .[] | select(.type == "PipeWire:Interface:Node"
                   and .info.props["node.name"] == "xdg-desktop-portal-hyprland") | .id ] as $casts
  | .[] | select(.type == "PipeWire:Interface:Link" and (.info["output-node-id"] as $o | $casts | index($o)))
  | $nodes[.info["input-node-id"] | tostring].info.props as $node
  | $clients[$node["client.id"] | tostring].info.props as $client
  | [ ($node["application.process.id"] // $client["application.process.id"] // ""),
      ($node["application.name"] // $client["application.name"] // ""),
      ($client["application.process.binary"] // "") ] | @tsv
' | sort -u)

for consumer in "${consumers[@]}"; do
  IFS=$'\t' read -r pid name binary <<<"$consumer"
  address=$("$here/find-window.sh" "$pid" "$name" "$binary")
  [ -n "$address" ] && { echo "$address"; exit 0; }
done
