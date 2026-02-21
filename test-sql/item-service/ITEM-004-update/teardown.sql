-- =============================================================
-- ITEM-004: Update Item — Teardown
-- API: POST /item-api/item/update
-- Purpose: Remove the test item after update test
-- DB: product_service
-- =============================================================

DELETE FROM item WHERE item_id = 9900000001;
