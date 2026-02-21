#!/usr/bin/env bash
# =============================================================
# ITEM-002: Add Item — Test Request
# API: POST /item-api/item/add
# Usage: ./test-request.sh <bearer_token>
# =============================================================

TOKEN="${1:?Usage: $0 <bearer_token>}"
BASE_URL="http://localhost:18180"

curl -s -X POST \
  "${BASE_URL}/item-api/item/add" \
  -H "Authorization: Bearer ${TOKEN}" \
  -H "Content-Type: application/json" \
  -d '{
    "itemName": "SkillTest",
    "itemSize": "XL"
  }' | python3 -m json.tool
