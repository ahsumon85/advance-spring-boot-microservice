-- =============================================================================
-- SALES-001: GET /sales-api/sales/find (Find All Sales) - Setup
-- DB: sales_service
-- Purpose: Insert test sales records so the GET /find endpoint returns
--          non-empty data for verification.
-- =============================================================================

-- Step 1: Cleanup previous test data (idempotency)
DELETE FROM sales WHERE sales_id IN (9900000001, 9900000002);

-- Step 2: Insert test sales records
-- Using INSERT IGNORE to safely re-run without errors on duplicate keys
INSERT IGNORE INTO sales (sales_id, price, product_name)
VALUES (9900000001, '1000', 'SkillTestProduct-A');

INSERT IGNORE INTO sales (sales_id, price, product_name)
VALUES (9900000002, '2000', 'SkillTestProduct-B');

-- Verification: confirm test data exists
SELECT sales_id, price, product_name
  FROM sales
 WHERE sales_id IN (9900000001, 9900000002);
