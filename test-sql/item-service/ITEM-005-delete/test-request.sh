#!/usr/bin/env bash
# =============================================================
# ITEM-005: Delete Item by ID — Test Request
# API: DELETE /item-api/item/delete/9900000001
# Usage: ./test-request.sh <bearer_token>
# =============================================================

TOKEN="${1:?Usage: $0 <bearer_token>}"
BASE_URL="http://localhost:18180"

curl -s -X DELETE \
  "${BASE_URL}/item-api/item/delete/9900000001" \
  -H "Authorization: Bearer ${TOKEN}" \
  -H "Content-Type: application/json" | python3 -m json.tool
