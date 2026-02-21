#!/usr/bin/env bash
set -uo pipefail

MYSQL_HOST="127.0.0.1"
MYSQL_PORT="13307"
MYSQL_USER="root"
MYSQL_PASS="root"
GATEWAY_URL="http://localhost:18180"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TEST_RESULTS_DIR="${SCRIPT_DIR}/test-results/$(date +%Y%m%d_%H%M%S)"
mkdir -p "$TEST_RESULTS_DIR"

PASS_COUNT=0
FAIL_COUNT=0
TOTAL_COUNT=0

log() { echo "[$(date '+%H:%M:%S')] $*"; }

mysql_exec() {
    local db_name="$1"
    local sql_file="$2"
    docker exec -i mysql-CURSOR mysql -u"$MYSQL_USER" -p"$MYSQL_PASS" "$db_name" < "$sql_file" 2>/dev/null
}

get_token() {
    local response
    response=$(curl -s -X POST "${GATEWAY_URL}/auth-api/oauth/token" \
        -H "Content-Type: application/x-www-form-urlencoded" \
        -u "mobile:pin" \
        -d "grant_type=password&username=admin&password=admin" 2>/dev/null)
    echo "$response" | python3 -c "import sys,json; print(json.load(sys.stdin)['access_token'])" 2>/dev/null
}

run_api_test() {
    local test_id="$1"
    local db_name="$2"
    local setup_sql="$3"
    local teardown_sql="$4"
    local test_request="$5"

    TOTAL_COUNT=$((TOTAL_COUNT + 1))
    log "=== [$test_id] START ==="

    local setup_ok=true
    local api_ok=true
    local teardown_ok=true
    local http_status=""
    local api_response=""

    # 1. Setup SQL
    if [ -f "$setup_sql" ]; then
        if mysql_exec "$db_name" "$setup_sql"; then
            log "  [SETUP] OK"
        else
            log "  [SETUP] FAILED"
            setup_ok=false
        fi
    fi

    # 2. API Call
    TOKEN=$(get_token)
    if [ -z "$TOKEN" ]; then
        log "  [TOKEN] FAILED - could not obtain OAuth2 token"
        api_ok=false
    else
        api_response=$(bash "$test_request" "$TOKEN" 2>&1)
        http_status=$(echo "$api_response" | grep -o 'HTTP_STATUS: [0-9]*' | grep -o '[0-9]*' || echo "")

        if [ -z "$http_status" ]; then
            http_status=$(curl -s -o /dev/null -w "%{http_code}" \
                -H "Authorization: Bearer $TOKEN" \
                "${GATEWAY_URL}/item-api/item/find" 2>/dev/null)
            api_response=$(bash "$test_request" "$TOKEN" 2>&1)
        fi

        if [ "$http_status" = "200" ] || [ "$http_status" = "201" ]; then
            log "  [API] OK (HTTP $http_status)"
        else
            log "  [API] FAILED (HTTP $http_status)"
            api_ok=false
        fi
        echo "$api_response" > "${TEST_RESULTS_DIR}/${test_id}-response.txt"
    fi

    # 3. Teardown SQL
    if [ -f "$teardown_sql" ]; then
        if mysql_exec "$db_name" "$teardown_sql"; then
            log "  [TEARDOWN] OK"
        else
            log "  [TEARDOWN] FAILED"
            teardown_ok=false
        fi
    fi

    # 4. Result
    local result="PASS"
    if ! $setup_ok || ! $api_ok || ! $teardown_ok; then
        result="FAIL"
        FAIL_COUNT=$((FAIL_COUNT + 1))
    else
        PASS_COUNT=$((PASS_COUNT + 1))
    fi

    echo "${test_id}|${result}|HTTP:${http_status}|setup:${setup_ok}|api:${api_ok}|teardown:${teardown_ok}" \
        >> "${TEST_RESULTS_DIR}/summary.txt"

    log "=== [$test_id] ${result} (HTTP ${http_status}) ===\n"
}

log "======================================================"
log "  API Test Suite — $(date '+%Y-%m-%d %H:%M:%S')"
log "======================================================"
log ""

# Item Service Tests
log "--- Item Service Tests ---"
run_api_test "ITEM-001" "product_service" \
    "${SCRIPT_DIR}/item-service/ITEM-001-find-all/setup.sql" \
    "${SCRIPT_DIR}/item-service/ITEM-001-find-all/teardown.sql" \
    "${SCRIPT_DIR}/item-service/ITEM-001-find-all/test-request.sh"

run_api_test "ITEM-002" "product_service" \
    "${SCRIPT_DIR}/item-service/ITEM-002-add/setup.sql" \
    "${SCRIPT_DIR}/item-service/ITEM-002-add/teardown.sql" \
    "${SCRIPT_DIR}/item-service/ITEM-002-add/test-request.sh"

run_api_test "ITEM-003" "product_service" \
    "${SCRIPT_DIR}/item-service/ITEM-003-find-by-id/setup.sql" \
    "${SCRIPT_DIR}/item-service/ITEM-003-find-by-id/teardown.sql" \
    "${SCRIPT_DIR}/item-service/ITEM-003-find-by-id/test-request.sh"

run_api_test "ITEM-004" "product_service" \
    "${SCRIPT_DIR}/item-service/ITEM-004-update/setup.sql" \
    "${SCRIPT_DIR}/item-service/ITEM-004-update/teardown.sql" \
    "${SCRIPT_DIR}/item-service/ITEM-004-update/test-request.sh"

run_api_test "ITEM-005" "product_service" \
    "${SCRIPT_DIR}/item-service/ITEM-005-delete/setup.sql" \
    "${SCRIPT_DIR}/item-service/ITEM-005-delete/teardown.sql" \
    "${SCRIPT_DIR}/item-service/ITEM-005-delete/test-request.sh"

# Sales Service Tests
log "--- Sales Service Tests ---"
run_api_test "SALES-001" "sales_service" \
    "${SCRIPT_DIR}/sales-service/SALES-001-find-all/setup.sql" \
    "${SCRIPT_DIR}/sales-service/SALES-001-find-all/teardown.sql" \
    "${SCRIPT_DIR}/sales-service/SALES-001-find-all/test-request.sh"

run_api_test "SALES-002" "sales_service" \
    "${SCRIPT_DIR}/sales-service/SALES-002-add/setup.sql" \
    "${SCRIPT_DIR}/sales-service/SALES-002-add/teardown.sql" \
    "${SCRIPT_DIR}/sales-service/SALES-002-add/test-request.sh"

run_api_test "SALES-003" "sales_service" \
    "${SCRIPT_DIR}/sales-service/SALES-003-find-by-id/setup.sql" \
    "${SCRIPT_DIR}/sales-service/SALES-003-find-by-id/teardown.sql" \
    "${SCRIPT_DIR}/sales-service/SALES-003-find-by-id/test-request.sh"

run_api_test "SALES-004" "sales_service" \
    "${SCRIPT_DIR}/sales-service/SALES-004-update/setup.sql" \
    "${SCRIPT_DIR}/sales-service/SALES-004-update/teardown.sql" \
    "${SCRIPT_DIR}/sales-service/SALES-004-update/test-request.sh"

run_api_test "SALES-005" "sales_service" \
    "${SCRIPT_DIR}/sales-service/SALES-005-delete/setup.sql" \
    "${SCRIPT_DIR}/sales-service/SALES-005-delete/teardown.sql" \
    "${SCRIPT_DIR}/sales-service/SALES-005-delete/test-request.sh"

# Summary
log "======================================================"
log "  RESULTS: ${PASS_COUNT} PASS / ${FAIL_COUNT} FAIL / ${TOTAL_COUNT} TOTAL"
log "  Details: ${TEST_RESULTS_DIR}/summary.txt"
log "======================================================"

# Data integrity check
log ""
log "--- Data Integrity Check ---"
ITEM_RESIDUAL=$(docker exec mysql-CURSOR mysql -u"$MYSQL_USER" -p"$MYSQL_PASS" product_service \
    -N -e "SELECT COUNT(*) FROM item WHERE item_id >= 9900000001;" 2>/dev/null)
SALES_RESIDUAL=$(docker exec mysql-CURSOR mysql -u"$MYSQL_USER" -p"$MYSQL_PASS" sales_service \
    -N -e "SELECT COUNT(*) FROM sales WHERE sales_id >= 9900000001;" 2>/dev/null)
SALES_NAME_RESIDUAL=$(docker exec mysql-CURSOR mysql -u"$MYSQL_USER" -p"$MYSQL_PASS" sales_service \
    -N -e "SELECT COUNT(*) FROM sales WHERE product_name = 'SkillTestProd';" 2>/dev/null)

log "  Residual test items (item_id >= 9900000001): ${ITEM_RESIDUAL:-?}"
log "  Residual test sales (sales_id >= 9900000001): ${SALES_RESIDUAL:-?}"
log "  Residual test sales (product_name='SkillTestProd'): ${SALES_NAME_RESIDUAL:-?}"

if [ "${ITEM_RESIDUAL:-1}" = "0" ] && [ "${SALES_RESIDUAL:-1}" = "0" ] && [ "${SALES_NAME_RESIDUAL:-1}" = "0" ]; then
    log "  Data Integrity: PASS (no residual test data)"
else
    log "  Data Integrity: FAIL (residual test data found)"
fi

exit $FAIL_COUNT
