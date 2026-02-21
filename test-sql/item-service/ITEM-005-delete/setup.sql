-- =============================================================
-- ITEM-005: Delete Item by ID — Setup
-- API: DELETE /item-api/item/delete/9900000001
-- Purpose: Insert the item that will be deleted by the API call
-- DB: product_service
-- =============================================================

-- 1. Cleanup from previous test runs (idempotency)
DELETE FROM item WHERE item_id = 9900000001;

-- 2. Insert the deletion target
INSERT IGNORE INTO item (item_id, item_name, item_size)
VALUES (9900000001, 'DelTarget', 'S');
