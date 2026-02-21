#!/usr/bin/env bash
# =============================================================================
# SALES-004: POST /sales-api/sales/update (Update Sales)
# Usage: ./test-request.sh <ACCESS_TOKEN>
# =============================================================================
set -euo pipefail

TOKEN="${1:?Usage: $0 <ACCESS_TOKEN>}"
BASE_URL="http://localhost:18180"

echo "=== SALES-004: POST /sales-api/sales/update ==="
curl -s -w "\nHTTP_STATUS: %{http_code}\n" \
  -X POST \
  -H "Authorization: Bearer ${TOKEN}" \
  -H "Content-Type: application/json" \
  -d '{"saleId":9900000001,"price":"5555","productName":"UpdatedProd"}' \
  "${BASE_URL}/sales-api/sales/update"
