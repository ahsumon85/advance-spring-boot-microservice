# ITEM-002: Add Item

## API Information

| Item       | Value                                    |
|------------|------------------------------------------|
| Method     | POST                                     |
| URL        | `/item-api/item/add`                     |
| Auth       | OAuth2 Bearer Token                      |
| Body       | `{"itemName":"...","itemSize":"..."}`    |
| Service    | micro-item-service                       |
| DB         | product_service (MySQL)                  |

## Phase 2: Code Path Trace

```
ItemController.createOrUpdateItem(@Valid @RequestBody ItemDTO itemDTO)
  → @PostMapping(value = {"/add", "/update"})
  → @Valid triggers Bean Validation on ItemDTO fields:
      - itemName: @Size(max=10, min=1)
      - itemSize: @Size(max=5, min=1)
  → ItemService.createOrUpdateItem(itemDTO)
    → @Transactional
    → copyItemDtoToEntity(itemDTO)   // BeanUtils.copyProperties
    → ItemRepo.save(itemEntity)
      → When itemId is null: INSERT INTO item (item_name, item_size) VALUES (?, ?)
      → When itemId is set:  UPDATE item SET item_name=?, item_size=? WHERE item_id=?
    → Returns BaseResponse("Item Saved Successfully", 201)
```

## Phase 3: DB Operations

### Tables Involved

| Table | Operation | Columns              | Conditions     |
|-------|-----------|----------------------|----------------|
| item  | INSERT    | item_name, item_size | (none — new row, item_id auto-generated) |

### Entity Mapping

```
ItemEntity → @Table(name = "item")
  - itemId   → @Column(name = "item_id")   BIGINT AUTO_INCREMENT PK
  - itemName → @Column(name = "item_name")  VARCHAR(10) — @Size(max=10,min=1)
  - itemSize → @Column(name = "item_size")  VARCHAR(5)  — @Size(max=5,min=1)
```

- No FK relationships — no parent data prerequisites
- `@GeneratedValue(strategy = IDENTITY)` — item_id assigned by DB

### Generated SQL (by Hibernate)

```sql
INSERT INTO item (item_name, item_size) VALUES (?, ?)
```

## Phase 4: External Dependencies

None — this endpoint does not call any external microservice.

## Setup Requirements

No precondition data needed (no FK constraints). Clean up any leftover test data from previous runs to ensure idempotency.

## Teardown Requirements

Delete the item created by the API call. Since item_id is auto-generated, identify by item_name='SkillTest' used in the test request.

## Verification Checklist

- [x] Controller mapping matches URL/Method (`POST /item/add`)
- [x] `@Valid` validation constraints identified (itemName, itemSize)
- [x] All Service method calls traced (`createOrUpdateItem`)
- [x] Repository call identified (`save` → INSERT when id is null)
- [x] All related tables identified (`item`)
- [x] No FK relationships — no parent data needed
- [x] No external service calls
- [x] SQL idempotency ensured
