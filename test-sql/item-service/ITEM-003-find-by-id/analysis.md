# ITEM-003: Find Item by ID

## API Information

| Item       | Value                                    |
|------------|------------------------------------------|
| Method     | GET                                      |
| URL        | `/item-api/item/find/by-id?id={itemId}` |
| Auth       | OAuth2 Bearer Token                      |
| Query Param| `id` (Long) — required                  |
| Service    | micro-item-service                       |
| DB         | product_service (MySQL)                  |

## Phase 2: Code Path Trace

```
ItemController.getItemById(@RequestParam Long id)
  → @GetMapping("/find/by-id")
  → [External REST Call — may fail silently]
      RestTemplate.getForEntity("http://sales-server/sales-api/sales/find/name/by-id?id=" + id, SalesDTO.class)
      → Wrapped in try/catch: exception is caught and printed, execution continues
      → salesDTO = response.getBody()
  → ItemService.findByProductId(id)
    → @Transactional
    → ItemRepo.findById(itemId)
      → SELECT * FROM item WHERE item_id = ?
    → .orElseThrow(() -> RecordNotFoundException)
      → Returns HTTP 500 if item not found
    → copyItemEntityToDto(itemEntity)
  → list.setSales(salesDTO.getPrice())
      ⚠️ If sales-server call failed, salesDTO is an empty SalesDTO()
         and getPrice() returns null → sales field will be null
  → Returns ItemDTO with HTTP 200
```

## Phase 3: DB Operations

### Tables Involved

| Table | Operation | Columns              | Conditions              |
|-------|-----------|----------------------|-------------------------|
| item  | SELECT    | item_id, item_name, item_size | `WHERE item_id = ?` |

### Entity Mapping

```
ItemEntity → @Table(name = "item")
  - itemId   → @Column(name = "item_id")   BIGINT AUTO_INCREMENT PK
  - itemName → @Column(name = "item_name")  VARCHAR(10)
  - itemSize → @Column(name = "item_size")  VARCHAR(5)
```

### Generated SQL (by Hibernate)

```sql
SELECT item_id, item_name, item_size FROM item WHERE item_id = ?
```

## Phase 4: External Dependencies

### REST Call to sales-server

| Item            | Value                                                      |
|-----------------|------------------------------------------------------------|
| Type            | Synchronous REST (RestTemplate)                            |
| Target Service  | sales-server (via Eureka service discovery)                |
| Method          | GET                                                        |
| URL             | `http://sales-server/sales-api/sales/find/name/by-id?id={id}` |
| Error Handling  | try/catch — exception logged, execution continues          |
| Response Usage  | `salesDTO.getPrice()` → set into `ItemDTO.sales`          |
| Mock Required   | No — call failure is handled gracefully (sales will be null) |

**Test Impact**: The sales-server may not be running during testing. The API will still return successfully but with `sales: null` in the response.

## Setup Requirements

Insert an item with `item_id=9900000001` so the query returns a valid result instead of `RecordNotFoundException`.

## Teardown Requirements

Delete the test item `item_id=9900000001`.

## Verification Checklist

- [x] Controller mapping matches URL/Method (`GET /item/find/by-id`)
- [x] `@RequestParam Long id` parameter identified
- [x] All Service method calls traced (`findByProductId`)
- [x] Repository call identified (`findById`)
- [x] WHERE condition identified (`item_id = ?`)
- [x] All related tables identified (`item`)
- [x] No FK relationships
- [x] External REST call identified (sales-server)
- [x] Error handling for external call analyzed (try/catch, fails silently)
- [x] RecordNotFoundException path identified (item not found → 500)
- [x] SQL idempotency ensured

### ⚠️ Manual Verification Needed

- [ ] If sales-server is running, verify `salesDTO.getPrice()` returns expected value
- [ ] If sales-server is NOT running, verify response has `sales: null` (graceful degradation)
