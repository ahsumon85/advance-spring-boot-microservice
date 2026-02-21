#!/usr/bin/env bash
# =============================================================
# ITEM-003: Find Item by ID — Test Request
# API: GET /item-api/item/find/by-id?id=9900000001
# Usage: ./test-request.sh <bearer_token>
# Note: sales-server may be down; response will have sales=null
# =============================================================

TOKEN="${1:?Usage: $0 <bearer_token>}"
BASE_URL="http://localhost:18180"

curl -s -X GET \
  "${BASE_URL}/item-api/item/find/by-id?id=9900000001" \
  -H "Authorization: Bearer ${TOKEN}" \
  -H "Content-Type: application/json" | python3 -m json.tool
