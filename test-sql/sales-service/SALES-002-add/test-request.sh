#!/usr/bin/env bash
# =============================================================================
# SALES-002: POST /sales-api/sales/add (Create Sales)
# Usage: ./test-request.sh <ACCESS_TOKEN>
# =============================================================================
set -euo pipefail

TOKEN="${1:?Usage: $0 <ACCESS_TOKEN>}"
BASE_URL="http://localhost:18180"

echo "=== SALES-002: POST /sales-api/sales/add ==="
curl -s -w "\nHTTP_STATUS: %{http_code}\n" \
  -X POST \
  -H "Authorization: Bearer ${TOKEN}" \
  -H "Content-Type: application/json" \
  -d '{"price":"9999","productName":"SkillTestProd"}' \
  "${BASE_URL}/sales-api/sales/add"
