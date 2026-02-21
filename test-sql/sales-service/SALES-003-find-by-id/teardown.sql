-- =============================================================================
-- SALES-003: GET /sales-api/sales/find/by-id (Find Sales By ID) - Teardown
-- DB: sales_service
-- Purpose: Remove the test sales record inserted by setup.sql.
--          Idempotent — safe to run multiple times.
-- =============================================================================

DELETE FROM sales WHERE sales_id = 9900000001;

-- Verification: confirm test data is removed
SELECT COUNT(*) AS remaining_test_rows
  FROM sales
 WHERE sales_id = 9900000001;
