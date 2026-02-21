-- =============================================================================
-- SALES-002: POST /sales-api/sales/add (Create Sales) - Setup
-- DB: sales_service
-- Purpose: Ensure a clean state before testing the add endpoint.
--          No precondition data needed since there are no FK dependencies.
-- =============================================================================

-- Step 1: Cleanup any leftover test data from previous runs
DELETE FROM sales WHERE sales_id >= 9900000001;

-- Step 2: Also cleanup by product_name in case a previous test inserted
--         with an auto-generated ID
DELETE FROM sales WHERE product_name = 'SkillTestProd';

-- Verification: confirm no test data remains
SELECT COUNT(*) AS remaining_test_rows
  FROM sales
 WHERE sales_id >= 9900000001
    OR product_name = 'SkillTestProd';
