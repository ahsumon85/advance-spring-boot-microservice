#!/usr/bin/env bash
# =============================================================
# ITEM-001: Find All Items — Test Request
# API: GET /item-api/item/find
# Usage: ./test-request.sh <bearer_token>
# =============================================================

TOKEN="${1:?Usage: $0 <bearer_token>}"
BASE_URL="http://localhost:18180"

curl -s -X GET \
  "${BASE_URL}/item-api/item/find" \
  -H "Authorization: Bearer ${TOKEN}" \
  -H "Content-Type: application/json" | python3 -m json.tool
