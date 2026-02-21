#!/usr/bin/env bash
# =============================================================================
# SALES-003: GET /sales-api/sales/find/by-id (Find Sales By ID)
# Usage: ./test-request.sh <ACCESS_TOKEN>
# =============================================================================
set -euo pipefail

TOKEN="${1:?Usage: $0 <ACCESS_TOKEN>}"
BASE_URL="http://localhost:18180"

echo "=== SALES-003: GET /sales-api/sales/find/by-id?id=9900000001 ==="
curl -s -w "\nHTTP_STATUS: %{http_code}\n" \
  -X GET \
  -H "Authorization: Bearer ${TOKEN}" \
  -H "Content-Type: application/json" \
  "${BASE_URL}/sales-api/sales/find/by-id?id=9900000001"
