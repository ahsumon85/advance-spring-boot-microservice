-- =============================================================================
-- SALES-001: GET /sales-api/sales/find (Find All Sales) - Teardown
-- DB: sales_service
-- Purpose: Remove test sales records inserted by setup.sql.
--          Idempotent — safe to run multiple times.
-- =============================================================================

DELETE FROM sales WHERE sales_id IN (9900000001, 9900000002);

-- Verification: confirm test data is removed
SELECT COUNT(*) AS remaining_test_rows
  FROM sales
 WHERE sales_id IN (9900000001, 9900000002);
