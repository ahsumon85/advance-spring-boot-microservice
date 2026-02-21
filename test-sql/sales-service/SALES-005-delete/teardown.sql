-- =============================================================================
-- SALES-005: DELETE /sales-api/sales/delete/{id} (Delete Sales) - Teardown
-- DB: sales_service
-- Purpose: Safety cleanup. The API call already deletes the record, but this
--          ensures cleanup in case the test was not executed or failed mid-way.
--          Idempotent — safe to run multiple times.
-- =============================================================================

-- DELETE IGNORE used since the record may already be gone after a successful API call
DELETE IGNORE FROM sales WHERE sales_id = 9900000001;

-- Verification: confirm no test data remains
SELECT COUNT(*) AS remaining_test_rows
  FROM sales
 WHERE sales_id = 9900000001;
