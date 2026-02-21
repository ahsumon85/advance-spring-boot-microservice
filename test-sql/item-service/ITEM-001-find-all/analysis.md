# ITEM-001: Find All Items

## API Information

| Item       | Value                                    |
|------------|------------------------------------------|
| Method     | GET                                      |
| URL        | `/item-api/item/find`                    |
| Auth       | OAuth2 Bearer Token                      |
| Service    | micro-item-service                       |
| DB         | product_service (MySQL)                  |

## Phase 2: Code Path Trace

```
ItemController.getAllItems()
  → @GetMapping("/find")
  → ItemService.findItemList()
    → @Transactional
    → ItemRepo.findAll()              // JpaRepository built-in method
      → SELECT * FROM item            // No WHERE clause
    → stream().map(copyItemEntityToDto).collect(toList())
  → Returns List<ItemDTO> with HTTP 200
```

## Phase 3: DB Operations

### Tables Involved

| Table | Operation | Columns              | Conditions |
|-------|-----------|----------------------|------------|
| item  | SELECT    | item_id, item_name, item_size | (none — full table scan) |

### Entity Mapping

```
ItemEntity → @Table(name = "item")
  - itemId   → @Column(name = "item_id")   BIGINT AUTO_INCREMENT PK
  - itemName → @Column(name = "item_name")  VARCHAR(10)
  - itemSize → @Column(name = "item_size")  VARCHAR(5)
```

- No `@Where` / `@SQLDelete` (no soft-delete)
- No FK relationships
- `@GeneratedValue(strategy = IDENTITY)` — DB auto-increment

### Generated SQL (by Hibernate)

```sql
SELECT item_id, item_name, item_size FROM item
```

## Phase 4: External Dependencies

None — this endpoint does not call any external microservice.

## Setup Requirements

The GET endpoint returns whatever rows exist in `item`. To guarantee a non-empty response, insert at least 2 test rows.

## Teardown Requirements

Delete the test rows inserted during setup. No cascading deletions needed (no FK children).

## Verification Checklist

- [x] Controller mapping matches URL/Method (`GET /item/find`)
- [x] All Service method calls traced (`findItemList`)
- [x] Repository call identified (`findAll`)
- [x] All related tables identified (`item`)
- [x] No FK relationships
- [x] No soft-delete conditions
- [x] No external service calls
- [x] SQL idempotency ensured (INSERT IGNORE / DELETE with WHERE)
