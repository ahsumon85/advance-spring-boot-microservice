# SALES-001: GET /sales-api/sales/find (Find All Sales)

## Phase 2: Endpoint Identification

| Item | Value |
|------|-------|
| HTTP Method | GET |
| Gateway URL | `http://localhost:18180/sales-api/sales/find` |
| Internal URL | `/sales/find` |
| Controller | `SalesController.getAllSales()` |
| Authentication | OAuth2 Bearer Token (required) |

### Controller Mapping

```java
@RestController
@RequestMapping("/sales")
public class SalesController {

    @GetMapping(value = "/find")
    public ResponseEntity<List<SalesDTO>> getAllSales() {
        List<SalesDTO> list = salesService.findSalesList();
        return new ResponseEntity<List<SalesDTO>>(list, HttpStatus.OK);
    }
}
```

- No `@RequestParam`, `@PathVariable`, or `@RequestBody` parameters.
- Returns `List<SalesDTO>` with HTTP 200.

## Phase 3: Code Path Trace

```
SalesController.getAllSales()
  └─ SalesService.findSalesList()          [@Transactional]
       └─ SalesRepo.findAll()              [JpaRepository built-in]
            └─ SELECT * FROM sales         [No WHERE, no ORDER BY]
       └─ stream().map(copySalesEntityToDto) → List<SalesDTO>
```

### DB Operations

| # | Operation | Table | Columns | Conditions |
|---|-----------|-------|---------|------------|
| 1 | SELECT | `sales` | `sales_id`, `price`, `product_name` | None (full table scan) |

### Entity Mapping

| Entity Field | Column | Type | Constraints |
|-------------|--------|------|-------------|
| `saleId` | `sales_id` | BIGINT | PK, AUTO_INCREMENT |
| `price` | `price` | VARCHAR(255) | — |
| `productName` | `product_name` | VARCHAR(255) | — |

- No `@Where`, `@SQLDelete`, or soft-delete annotations.
- No `@OrderBy` — results returned in DB default order.

## Phase 4: External Dependencies

**None.** This API performs a simple local DB query with no external service calls (no RestTemplate, WebClient, FeignClient, or Kafka usage).

## Test Data Requirements

The API returns all rows from the `sales` table. To verify a non-empty response, at least 1-2 test records must exist.

### Preconditions
- No specific WHERE conditions — any record in `sales` will be returned.

### Expected Response
- HTTP 200 with JSON array of `SalesDTO` objects.
- Each object contains: `saleId`, `price`, `productName`.
