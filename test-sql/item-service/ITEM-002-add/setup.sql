-- =============================================================
-- ITEM-002: Add Item — Setup
-- API: POST /item-api/item/add
-- Purpose: No precondition data needed (no FK).
--          Clean up leftover test data from previous runs.
-- DB: product_service
-- =============================================================

-- Cleanup: remove any test data from previous runs
DELETE FROM item WHERE item_id >= 9900000001;
DELETE FROM item WHERE item_name = 'SkillTest';
