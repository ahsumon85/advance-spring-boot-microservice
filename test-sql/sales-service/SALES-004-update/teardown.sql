-- =============================================================================
-- SALES-004: POST /sales-api/sales/update (Update Sales) - Teardown
-- DB: sales_service
-- Purpose: Remove the test sales record used for the update test.
--          Idempotent — safe to run multiple times.
-- =============================================================================

DELETE FROM sales WHERE sales_id = 9900000001;

-- Verification: confirm test data is removed
SELECT COUNT(*) AS remaining_test_rows
  FROM sales
 WHERE sales_id = 9900000001;
