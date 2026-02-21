-- =============================================================
-- ITEM-001: Find All Items — Setup
-- API: GET /item-api/item/find
-- Purpose: Insert test items so the GET returns non-empty data
-- DB: product_service
-- =============================================================

-- 1. Cleanup from previous test runs (idempotency)
DELETE FROM item WHERE item_id IN (9900000001, 9900000002);

-- 2. Insert test items
INSERT IGNORE INTO item (item_id, item_name, item_size)
VALUES (9900000001, 'TestItem1', 'M');

INSERT IGNORE INTO item (item_id, item_name, item_size)
VALUES (9900000002, 'TestItem2', 'L');
