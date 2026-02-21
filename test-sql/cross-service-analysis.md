# Cross-Service Dependency Analysis

## Identified Cross-Service Calls

### Item-Service → Sales-Service (ITEM-003: find-by-id)

**Source**: `ItemController.getItemById()`
```
String url = "http://sales-server/sales-api/sales/find/name/by-id?id=" + id;
ResponseEntity<SalesDTO> response = restTemplate.getForEntity(url, SalesDTO.class);
```

**Issue**: The URL `/sales-api/sales/find/name/by-id` does **not** exist in `SalesController`.
The closest endpoint is `/sales-api/sales/find/by-id`.
This call is wrapped in `try/catch` and fails silently — the `sales` field in the response will be `null`.

**Impact on Testing**: 
- ITEM-003 will return 200 even without sales data (sales field = null)
- No cross-DB setup/teardown SQL needed for this case
- If the URL were correct, we would need to insert matching sales records in `sales_service.sales` table

### Other Services
- No other cross-service REST calls found
- No Kafka/async messaging detected
- No shared database access between services

## Conclusion
The only cross-service dependency (item→sales via RestTemplate) has a URL mismatch
and fails silently. No cross-DB setup/teardown SQL is required.
