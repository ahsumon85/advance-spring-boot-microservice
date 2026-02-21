# SALES-002: POST /sales-api/sales/add (Create Sales)

## Phase 2: Endpoint Identification

| Item | Value |
|------|-------|
| HTTP Method | POST |
| Gateway URL | `http://localhost:18180/sales-api/sales/add` |
| Internal URL | `/sales/add` |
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

- `@RequestBody SalesDTO` — expects JSON with `saleId` (optional for add), `price`, `productName`.
- Shared endpoint for both add and update; behavior depends on whether `saleId` is set.

## Phase 3: Code Path Trace

```
SalesController.createOrUpdateSales(@RequestBody SalesDTO)
  └─ SalesService.createOrUpdateSales(salesDTO)    [@Transactional]
       └─ copySalesDtoToEntity(salesDTO)
            └─ BeanUtils.copyProperties(salesDTO, salesEntity)
       └─ SalesRepo.save(salesEntity)               [JpaRepository built-in]
            └─ saleId == null → INSERT INTO sales (price, product_name) VALUES (?, ?)
            └─ saleId != null → UPDATE sales SET price=?, product_name=? WHERE sales_id=?
       └─ return BaseResponse(SAVE_SUCCESS_MESSAGE, 201)
```

### DB Operations (Add — saleId is null)

| # | Operation | Table | Columns | Conditions |
|---|-----------|-------|---------|------------|
| 1 | INSERT | `sales` | `price`, `product_name` | None (new row, AUTO_INCREMENT PK) |

### Entity Mapping

| Entity Field | Column | Type | Constraints |
|-------------|--------|------|-------------|
| `saleId` | `sales_id` | BIGINT | PK, AUTO_INCREMENT |
| `price` | `price` | VARCHAR(255) | — |
| `productName` | `product_name` | VARCHAR(255) | — |

### Behavior Notes
- When `saleId` is **null** (or absent in JSON), JPA performs an INSERT with auto-generated PK.
- No FK constraints — no parent table data required.
- No unique constraints on `price` or `product_name`.
- No `@Valid` on DTO fields — no bean validation.

## Phase 4: External Dependencies

**None.** No external service calls detected.

## Test Data Requirements

### Preconditions
- No precondition data needed — table has no FK dependencies.
- Clean state: ensure no leftover test data that could cause confusion.

### Expected Response
- HTTP 200 with `BaseResponse`: `{"message":"Sales Data saved successfully","statusCode":201}`

### Side Effects
- A new row is inserted into `sales` with an auto-generated `sales_id`.
