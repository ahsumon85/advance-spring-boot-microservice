#!/usr/bin/env bash
# =============================================================================
# SALES-001: GET /sales-api/sales/find (Find All Sales)
# Usage: ./test-request.sh <ACCESS_TOKEN>
# =============================================================================
set -euo pipefail

TOKEN="${1:?Usage: $0 <ACCESS_TOKEN>}"
BASE_URL="http://localhost:18180"

echo "=== SALES-001: GET /sales-api/sales/find ==="
curl -s -w "\nHTTP_STATUS: %{http_code}\n" \
  -X GET \
  -H "Authorization: Bearer ${TOKEN}" \
  -H "Content-Type: application/json" \
  "${BASE_URL}/sales-api/sales/find"
