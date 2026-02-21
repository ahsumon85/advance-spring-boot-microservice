-- =============================================================
-- ITEM-003: Find Item by ID — Setup
-- API: GET /item-api/item/find/by-id?id=9900000001
-- Purpose: Insert a test item so the findById query succeeds
-- DB: product_service
-- =============================================================

-- 1. Cleanup from previous test runs (idempotency)
DELETE FROM item WHERE item_id = 9900000001;

-- 2. Insert test item
INSERT IGNORE INTO item (item_id, item_name, item_size)
VALUES (9900000001, 'FindTest', 'M');
