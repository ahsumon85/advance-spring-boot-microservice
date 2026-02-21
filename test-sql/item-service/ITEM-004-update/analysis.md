# ITEM-004: Update Item

## API Information

| Item       | Value                                           |
|------------|-------------------------------------------------|
| Method     | POST                                            |
| URL        | `/item-api/item/update`                         |
| Auth       | OAuth2 Bearer Token                             |
| Body       | `{"itemId":...,"itemName":"...","itemSize":"..."}` |
| Service    | micro-item-service                              |
| DB         | product_service (MySQL)                         |

## Phase 2: Code Path Trace

```
ItemController.createOrUpdateItem(@Valid @RequestBody ItemDTO itemDTO)
  → @PostMapping(value = {"/add", "/update"})
  → Same handler as ITEM-002 (add)
  → @Valid triggers Bean Validation on ItemDTO fields:
      - itemName: @Size(max=10, min=1)
      - itemSize: @Size(max=5, min=1)
  → ItemService.createOrUpdateItem(itemDTO)
    → @Transactional
    → copyItemDtoToEntity(itemDTO)   // BeanUtils.copyProperties
      → itemEntity.itemId is SET (from request body)
    → ItemRepo.save(itemEntity)
      → JPA merge: When itemId is non-null, Hibernate performs:
        1. SELECT * FROM item WHERE item_id = ?  (existence check)
        2. UPDATE item SET item_name=?, item_size=? WHERE item_id=?
      → ⚠️ If item_id does not exist, JPA performs INSERT instead
    → Returns BaseResponse("Item Saved Successfully", 201)
```

## Phase 3: DB Operations

### Tables Involved

| Table | Operation | Columns                       | Conditions           |
|-------|-----------|-------------------------------|----------------------|
| item  | SELECT    | item_id, item_name, item_size | `WHERE item_id = ?`  |
| item  | UPDATE    | item_name, item_size          | `WHERE item_id = ?`  |

### Entity Mapping

```
ItemEntity → @Table(name = "item")
  - itemId   → @Column(name = "item_id")   BIGINT AUTO_INCREMENT PK
  - itemName → @Column(name = "item_name")  VARCHAR(10) — @Size(max=10,min=1)
  - itemSize → @Column(name = "item_size")  VARCHAR(5)  — @Size(max=5,min=1)
```

### Generated SQL (by Hibernate)

```sql
-- Step 1: Existence check (JPA merge)
SELECT item_id, item_name, item_size FROM item WHERE item_id = ?

-- Step 2: Update
UPDATE item SET item_name = ?, item_size = ? WHERE item_id = ?
```

## Phase 4: External Dependencies

None — this endpoint does not call any external microservice.

## Setup Requirements

Insert an item with `item_id=9900000001` so there is a row to update. Without this, JPA would perform an INSERT instead of UPDATE.

## Teardown Requirements

Delete the test item `item_id=9900000001` to clean up.

## Verification Checklist

- [x] Controller mapping matches URL/Method (`POST /item/update`)
- [x] Same handler as `/add` — differentiated by presence of `itemId` in body
- [x] `@Valid` validation constraints identified (itemName, itemSize)
- [x] All Service method calls traced (`createOrUpdateItem`)
- [x] Repository call identified (`save` → SELECT then UPDATE when id is set)
- [x] All related tables identified (`item`)
- [x] No FK relationships
- [x] No external service calls
- [x] SQL idempotency ensured
