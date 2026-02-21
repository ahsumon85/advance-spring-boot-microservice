# SALES-003: GET /sales-api/sales/find/by-id (Find Sales By ID)

## Phase 2: Endpoint Identification

| Item | Value |
|------|-------|
| HTTP Method | GET |
| Gateway URL | `http://localhost:18180/sales-api/sales/find/by-id?id=9900000001` |
| Internal URL | `/sales/find/by-id?id={id}` |
| Controller | `SalesController.getSalesById()` |
| Authentication | OAuth2 Bearer Token (required) |

### Controller Mapping

```java
@GetMapping(value = "/find/by-id")
public ResponseEntity<SalesDTO> getSalesById(@RequestParam Long id) {
    SalesDTO list = salesService.findBySalesId(id);
    return new ResponseEntity<SalesDTO>(list, HttpStatus.OK);
}
```

- `@RequestParam Long id` — required query parameter.
- Returns single `SalesDTO` with HTTP 200.

## Phase 3: Code Path Trace

```
SalesController.getSalesById(@RequestParam Long id)
  └─ SalesService.findBySalesId(salesId)            [@Transactional]
       └─ SalesRepo.findById(salesId)               [JpaRepository built-in]
            └─ SELECT * FROM sales WHERE sales_id = ?
       ├─ [Found] → copySalesEntityToDto() → return SalesDTO
       └─ [Not Found] → throw RecordNotFoundException
            └─ HTTP 500 (handled by CustomExceptionHandler)
```

### DB Operations

| # | Operation | Table | Columns | Conditions |
|---|-----------|-------|---------|------------|
| 1 | SELECT | `sales` | `sales_id`, `price`, `product_name` | `WHERE sales_id = ?` |

### Entity Mapping

| Entity Field | Column | Type | Constraints |
|-------------|--------|------|-------------|
| `saleId` | `sales_id` | BIGINT | PK, AUTO_INCREMENT |
| `price` | `price` | VARCHAR(255) | — |
| `productName` | `product_name` | VARCHAR(255) | — |

### Error Handling
- If `findById()` returns empty, `RecordNotFoundException` is thrown.
- Exception message: `"Sales id '{salesId}' does not exist !"`
- Handled by `CustomExceptionHandler` — returns HTTP 500.

## Phase 4: External Dependencies

**None.** No external service calls detected.

## Test Data Requirements

### Preconditions
- A record with `sales_id = 9900000001` must exist in `sales` table.

### Expected Response (Success)
- HTTP 200 with `SalesDTO`: `{"saleId":9900000001,"price":"1000","productName":"SkillTestProduct-A"}`

### Expected Response (Not Found)
- HTTP 500 with error response when the ID does not exist.
