-- =============================================================================
-- SALES-005: DELETE /sales-api/sales/delete/{id} (Delete Sales) - Setup
-- DB: sales_service
-- Purpose: Insert a test sales record as the deletion target.
-- =============================================================================

-- Step 1: Cleanup previous test data (idempotency)
DELETE FROM sales WHERE sales_id = 9900000001;

-- Step 2: Insert the record to be deleted by the API call
-- Using INSERT IGNORE for safe re-runs
INSERT IGNORE INTO sales (sales_id, price, product_name)
VALUES (9900000001, '7777', 'DeleteTargetProd');

-- Verification: confirm test data exists
SELECT sales_id, price, product_name
  FROM sales
 WHERE sales_id = 9900000001;
