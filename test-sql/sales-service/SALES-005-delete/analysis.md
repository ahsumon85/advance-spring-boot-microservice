# SALES-005: DELETE /sales-api/sales/delete/{id} (Delete Sales By ID)

## Phase 2: Endpoint Identification

| Item | Value |
|------|-------|
| HTTP Method | DELETE |
| Gateway URL | `http://localhost:18180/sales-api/sales/delete/9900000001` |
| Internal URL | `/sales/delete/{id}` |
| Controller | `SalesController.deleteSalesById()` |
| Authentication | OAuth2 Bearer Token (required) |

### Controller Mapping

```java
@DeleteMapping(value = "/delete/{id}")
public ResponseEntity<BaseResponse> deleteSalesById(@PathVariable("id") Long id) {
    BaseResponse response = salesService.deleteSales(id);
    return new ResponseEntity<>(response, HttpStatus.OK);
}
```

- `@PathVariable("id") Long id` — sales ID in the URL path.
- Returns `BaseResponse` with HTTP 200.

## Phase 3: Code Path Trace

```
SalesController.deleteSalesById(@PathVariable Long id)
  └─ SalesService.deleteSales(salesId)              [@Transactional]
       └─ SalesRepo.existsById(salesId)             [JpaRepository built-in]
            └─ SELECT COUNT(*) FROM sales WHERE sales_id = ?
       ├─ [Exists = true]
       │    └─ SalesRepo.deleteById(salesId)
       │         └─ SELECT * FROM sales WHERE sales_id = ?  (load before delete)
       │         └─ DELETE FROM sales WHERE sales_id = ?
       │    └─ return BaseResponse(DELETE_SUCCESS_MESSAGE, 200)
       └─ [Exists = false]
            └─ throw RecordNotFoundException
                 └─ "No record found for given id: {salesId}"
                 └─ HTTP 500 (handled by CustomExceptionHandler)
```

### DB Operations

| # | Operation | Table | Columns | Conditions |
|---|-----------|-------|---------|------------|
| 1 | SELECT (existsById) | `sales` | `sales_id` | `WHERE sales_id = ?` |
| 2 | SELECT (load) | `sales` | `sales_id`, `price`, `product_name` | `WHERE sales_id = ?` |
| 3 | DELETE | `sales` | — | `WHERE sales_id = ?` |

### Entity Mapping

| Entity Field | Column | Type | Constraints |
|-------------|--------|------|-------------|
| `saleId` | `sales_id` | BIGINT | PK, AUTO_INCREMENT |
| `price` | `price` | VARCHAR(255) | — |
| `productName` | `product_name` | VARCHAR(255) | — |

### Behavior Notes
- Service first checks `existsById()` before attempting delete.
- If the record does not exist, `RecordNotFoundException` is thrown (HTTP 500).
- No `@SQLDelete` — performs a hard delete (physical row removal).
- No cascade — no child tables are affected.
- No soft-delete pattern (`@Where`) detected.

## Phase 4: External Dependencies

**None.** No external service calls detected.

## Test Data Requirements

### Preconditions
- A record with `sales_id = 9900000001` must exist as the deletion target.
- If absent, the API returns HTTP 500 (RecordNotFoundException).

### Expected Response (Success)
- HTTP 200 with `BaseResponse`: `{"message":"Sales Data deleted successfully","statusCode":200}`

### Side Effects
- The row with `sales_id = 9900000001` is physically deleted from the `sales` table.
- After API execution, the record no longer exists — teardown only needs a safety cleanup.
