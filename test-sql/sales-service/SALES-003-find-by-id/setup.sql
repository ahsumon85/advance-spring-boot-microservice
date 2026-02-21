-- =============================================================================
-- SALES-003: GET /sales-api/sales/find/by-id (Find Sales By ID) - Setup
-- DB: sales_service
-- Purpose: Insert a test sales record so findById returns a valid result.
-- =============================================================================

-- Step 1: Cleanup previous test data (idempotency)
DELETE FROM sales WHERE sales_id = 9900000001;

-- Step 2: Insert test sales record
-- Using INSERT IGNORE for safe re-runs
INSERT IGNORE INTO sales (sales_id, price, product_name)
VALUES (9900000001, '1000', 'SkillTestProduct-A');

-- Verification: confirm test data exists
SELECT sales_id, price, product_name
  FROM sales
 WHERE sales_id = 9900000001;
