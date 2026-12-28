#!/usr/bin/env bash
# Uploads each moderation test image as a user and sends it as a chat message,
# exactly like the iOS app does, then prints the moderation outcome.
# Usage: TOKENS_FILE=/path/to/tokens.txt CID=messaging/modtest-1 bash TestAssets/send_image_tests.sh
set -euo pipefail

KEY=$(grep -o 'strm_pk_[A-Za-z0-9_]*' .stream/creds.yaml | head -1)
TOKENS_FILE=${TOKENS_FILE:-/tmp/mkt_tokens.txt}
SENDER=${SENDER:-kofi_seller}
CID=${CID:-messaging/modtest-1}
TOK=$(grep "^${SENDER}=" "$TOKENS_FILE" | cut -d= -f2)
BASE="https://chat.stream-io-api.com"

for img in "$@"; do
  name=$(basename "$img")
  url=$(curl -s -X POST "$BASE/channels/$CID/image?api_key=$KEY" \
    -H "Authorization: $TOK" -H "stream-auth-type: jwt" \
    -F "file=@$img;type=image/jpeg" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("file",""))')
  body=$(python3 -c 'import json,sys; print(json.dumps({"message":{"text":"Photos for the listing","attachments":[{"type":"image","image_url":sys.argv[1],"fallback":sys.argv[2]}]}}))' "$url" "$name")
  curl -s -X POST "$BASE/channels/$CID/message?api_key=$KEY" \
    -H "Authorization: $TOK" -H "stream-auth-type: jwt" -H "Content-Type: application/json" \
    -d "$body" | python3 -c '
import json, sys
d = json.load(sys.stdin)
m = d.get("message")
if not isinstance(m, dict):
    print(sys.argv[1], "| API error:", json.dumps(d)[:300]); sys.exit()
mod = m.get("moderation") or m.get("moderation_details")
print(sys.argv[1], "| type:", m.get("type"), "| text:", (m.get("text") or "")[:60],
      "| attachments:", len(m.get("attachments") or []), "| shadowed:", m.get("shadowed"),
      "| moderation:", json.dumps(mod)[:500] if mod else "-")
' "$name"
done
