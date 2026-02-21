-- =============================================================================
-- SALES-002: POST /sales-api/sales/add (Create Sales) - Teardown
-- DB: sales_service
-- Purpose: Delete the sales record created by the API call.
--          Matches by product_name since the auto-generated sales_id is unknown.
--          Idempotent — safe to run multiple times.
-- =============================================================================

-- Delete by product_name used in the test request body
DELETE FROM sales WHERE product_name = 'SkillTestProd';

-- Also cleanup any test-range IDs just in case
DELETE FROM sales WHERE sales_id >= 9900000001;

-- Verification: confirm test data is removed
SELECT COUNT(*) AS remaining_test_rows
  FROM sales
 WHERE product_name = 'SkillTestProd'
    OR sales_id >= 9900000001;
