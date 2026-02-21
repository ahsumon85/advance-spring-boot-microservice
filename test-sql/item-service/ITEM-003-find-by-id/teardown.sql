-- =============================================================
-- ITEM-003: Find Item by ID — Teardown
-- API: GET /item-api/item/find/by-id?id=9900000001
-- Purpose: Remove the test item inserted during setup
-- DB: product_service
-- =============================================================

DELETE FROM item WHERE item_id = 9900000001;
