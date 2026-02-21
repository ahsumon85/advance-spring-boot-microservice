-- =============================================================
-- ITEM-004: Update Item — Setup
-- API: POST /item-api/item/update
-- Purpose: Insert an item to be updated by the API call
-- DB: product_service
-- =============================================================

-- 1. Cleanup from previous test runs (idempotency)
DELETE FROM item WHERE item_id = 9900000001;

-- 2. Insert the item that will be updated
INSERT IGNORE INTO item (item_id, item_name, item_size)
VALUES (9900000001, 'BeforeUpd', 'M');
