-- =============================================================
-- ITEM-002: Add Item — Teardown
-- API: POST /item-api/item/add
-- Purpose: Delete the item created by the API call.
--          Since item_id is auto-generated, match by item_name.
-- DB: product_service
-- =============================================================

DELETE FROM item WHERE item_name = 'SkillTest';
