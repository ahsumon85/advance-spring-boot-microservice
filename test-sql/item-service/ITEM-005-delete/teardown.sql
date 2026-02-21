-- =============================================================
-- ITEM-005: Delete Item by ID — Teardown
-- API: DELETE /item-api/item/delete/9900000001
-- Purpose: Safety cleanup. The API already deletes the item,
--          but this handles cases where the test was not run
--          or the API call failed before deletion.
-- DB: product_service
-- =============================================================

DELETE IGNORE FROM item WHERE item_id = 9900000001;
