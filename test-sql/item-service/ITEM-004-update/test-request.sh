#!/usr/bin/env bash
# =============================================================
# ITEM-004: Update Item — Test Request
# API: POST /item-api/item/update
# Usage: ./test-request.sh <bearer_token>
# =============================================================

TOKEN="${1:?Usage: $0 <bearer_token>}"
BASE_URL="http://localhost:18180"

curl -s -X POST \
  "${BASE_URL}/item-api/item/update" \
  -H "Authorization: Bearer ${TOKEN}" \
  -H "Content-Type: application/json" \
  -d '{
    "itemId": 9900000001,
    "itemName": "Updated",
    "itemSize": "S"
  }' | python3 -m json.tool
