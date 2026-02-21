-- =============================================================
-- ITEM-001: Find All Items — Teardown
-- API: GET /item-api/item/find
-- Purpose: Remove test items inserted during setup
-- DB: product_service
-- =============================================================

DELETE FROM item WHERE item_id IN (9900000001, 9900000002);
