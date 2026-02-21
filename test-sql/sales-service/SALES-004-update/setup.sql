-- =============================================================================
-- SALES-004: POST /sales-api/sales/update (Update Sales) - Setup
-- DB: sales_service
-- Purpose: Insert a test sales record that will be the target of the update.
-- =============================================================================

-- Step 1: Cleanup previous test data (idempotency)
DELETE FROM sales WHERE sales_id = 9900000001;

-- Step 2: Insert the record to be updated
-- Using INSERT IGNORE for safe re-runs
INSERT IGNORE INTO sales (sales_id, price, product_name)
VALUES (9900000001, '1000', 'OriginalProd');

-- Verification: confirm test data exists with original values
SELECT sales_id, price, product_name
  FROM sales
 WHERE sales_id = 9900000001;
