#!/usr/bin/env bash
# Hard-deletes the listings and chat messages that the UI tests create, so the demo data stays clean.
# Run from the repo root after `xcodebuild test`. Review-queue items are kept for the dashboard.
set -euo pipefail

listing_ids=$(getstream api GetOrCreateChannel --type marketplace --id listings \
  --request '{"state":true,"messages":{"limit":100}}' \
  --jq '.messages[] | select(.text | startswith("UI test")) | .id')

chat_ids=$(getstream api GetOrCreateChannel --type messaging --id deal-bike-maya-jordan_buyer \
  --request '{"state":true,"messages":{"limit":100}}' \
  --jq '.messages[] | select((.text | startswith("Text me on")) or (.text | startswith("Pay with Zelle"))) | .id')

for id in $listing_ids $chat_ids; do
  id=${id//\"/}
  getstream api DeleteMessage --id "$id" --request '{"hard":true}' --jq '.message.id'
done
