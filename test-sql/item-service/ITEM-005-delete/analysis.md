# ITEM-005: Delete Item by ID

## API Information

| Item       | Value                                    |
|------------|------------------------------------------|
| Method     | DELETE                                   |
| URL        | `/item-api/item/delete/{id}`             |
| Auth       | OAuth2 Bearer Token                      |
| Path Param | `id` (Long) — required                  |
| Service    | micro-item-service                       |
| DB         | product_service (MySQL)                  |

## Phase 2: Code Path Trace

```
ItemController.deleteItemById(@PathVariable("id") Long id)
  → @DeleteMapping("/delete/{id}")
  → ItemService.deleteItemById(id)
    → @Transactional
    → ItemRepo.existsById(itemId)
      → SELECT COUNT(*) FROM item WHERE item_id = ?
      → Returns true/false
    → [Branch: item exists]
        ItemRepo.deleteById(itemId)
          → DELETE FROM item WHERE item_id = ?
        → Returns BaseResponse("Item Deleted Successfully", 200)
    → [Branch: item does NOT exist]
        throw RecordNotFoundException("No record found for given id: " + itemId)
          → Returns HTTP 500
```

## Phase 3: DB Operations

### Tables Involved

| Table | Operation | Columns  | Conditions           |
|-------|-----------|----------|----------------------|
| item  | SELECT    | item_id  | `WHERE item_id = ?` (existsById) |
| item  | DELETE    | (all)    | `WHERE item_id = ?`  |

### Entity Mapping

```
ItemEntity → @Table(name = "item")
  - itemId   → @Column(name = "item_id")   BIGINT AUTO_INCREMENT PK
  - itemName → @Column(name = "item_name")  VARCHAR(10)
  - itemSize → @Column(name = "item_size")  VARCHAR(5)
```

- No `@SQLDelete` — physical delete (not soft delete)
- No FK children — no cascade needed

### Generated SQL (by Hibernate)

```sql
-- Step 1: Existence check
SELECT COUNT(*) FROM item WHERE item_id = ?

-- Step 2: Delete (only if exists)
DELETE FROM item WHERE item_id = ?
```

## Phase 4: External Dependencies

None — this endpoint does not call any external microservice.

## Setup Requirements

Insert an item with `item_id=9900000001` as the deletion target. Without this, the API returns `RecordNotFoundException` (HTTP 500).

## Teardown Requirements

The item is already deleted by the API call itself. Run a `DELETE IGNORE` as a safety net in case the test was not executed or failed before the API call.

## Verification Checklist

- [x] Controller mapping matches URL/Method (`DELETE /item/delete/{id}`)
- [x] `@PathVariable("id")` parameter identified
- [x] All Service method calls traced (`deleteItemById`)
- [x] Repository calls identified (`existsById` → `deleteById`)
- [x] Conditional branch analyzed (exists → delete, not exists → exception)
- [x] All related tables identified (`item`)
- [x] No FK relationships — no cascade needed
- [x] Physical delete confirmed (no `@SQLDelete`)
- [x] No external service calls
- [x] SQL idempotency ensured
