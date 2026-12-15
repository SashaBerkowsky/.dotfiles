#!/usr/bin/env bash
# Claude Code status line. Prints the model and subscription usage, and caches
# the rate limits for the quickshell ClaudeUsage service.
input=$(cat)
cache="${XDG_CACHE_HOME:-$HOME/.cache}/claude-usage.json"

limits=$(jq -c --argjson now "$(date +%s)" \
  '.rate_limits // empty | {five_hour, seven_day, updated_at: $now}' <<<"$input" 2>/dev/null)
# Written in place (not renamed) so quickshell's file watch keeps the same inode.
[ -n "$limits" ] && printf '%s\n' "$limits" >"$cache"

jq -r '[
  .model.display_name,
  (.rate_limits.five_hour.used_percentage // empty | "5h \(round)%"),
  (.rate_limits.seven_day.used_percentage // empty | "7d \(round)%")
] | map(select(. != null)) | join(" · ")' <<<"$input"
