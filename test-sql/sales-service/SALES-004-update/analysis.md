# SALES-004: POST /sales-api/sales/update (Update Sales)

## Phase 2: Endpoint Identification

| Item | Value |
|------|-------|
| HTTP Method | POST |
| Gateway URL | `http://localhost:18180/sales-api/sales/update` |
| Internal URL | `/sales/update` |
| Controller | `SalesController.createOrUpdateSales()` |
| Authentication | OAuth2 Bearer Token (required) |

### Controller Mapping

```java
@PostMapping(value = { "/add", "/update" })
public ResponseEntity<BaseResponse> createOrUpdateSales(@RequestBody SalesDTO userDTO) {
    BaseResponse response = salesService.createOrUpdateSales(userDTO);
    return new ResponseEntity<>(response, HttpStatus.OK);
}
```

- Same handler as SALES-002 (add). The `/add` and `/update` paths share a single method.
- `@RequestBody SalesDTO` — when `saleId` is provided, JPA performs an UPDATE.

## Phase 3: Code Path Trace

```
SalesController.createOrUpdateSales(@RequestBody SalesDTO)
  └─ SalesService.createOrUpdateSales(salesDTO)    [@Transactional]
       └─ copySalesDtoToEntity(salesDTO)
            └─ BeanUtils.copyProperties(salesDTO, salesEntity)
            └─ salesEntity.saleId = 9900000001 (from DTO)
       └─ SalesRepo.save(salesEntity)               [JpaRepository built-in]
            └─ saleId != null → EntityManager.merge()
            └─ SELECT sales_id FROM sales WHERE sales_id = ?  (existence check)
            └─ UPDATE sales SET price = ?, product_name = ? WHERE sales_id = ?
       └─ return BaseResponse(SAVE_SUCCESS_MESSAGE, 201)
```

### DB Operations (Update — saleId is set)

| # | Operation | Table | Columns | Conditions |
|---|-----------|-------|---------|------------|
| 1 | SELECT | `sales` | `sales_id` | `WHERE sales_id = ?` (merge existence check) |
| 2 | UPDATE | `sales` | `price`, `product_name` | `WHERE sales_id = ?` |

### Entity Mapping

| Entity Field | Column | Type | Constraints |
|-------------|--------|------|-------------|
| `saleId` | `sales_id` | BIGINT | PK, AUTO_INCREMENT |
| `price` | `price` | VARCHAR(255) | — |
| `productName` | `product_name` | VARCHAR(255) | — |

### Behavior Notes
- When `saleId` is **set** in the request body, JPA's `save()` triggers `merge()`.
- If the ID does not exist, JPA will INSERT instead of UPDATE (upsert behavior).
- No optimistic locking (`@Version` not present) — last write wins.

## Phase 4: External Dependencies

**None.** No external service calls detected.

## Test Data Requirements

### Preconditions
- A record with `sales_id = 9900000001` must exist to test UPDATE behavior.
- If the record does not exist, JPA will INSERT (which is the add behavior, not update).

### Expected Response
- HTTP 200 with `BaseResponse`: `{"message":"Sales Data saved successfully","statusCode":201}`

### Side Effects
- The `price` and `product_name` columns for `sales_id = 9900000001` are overwritten.
