# Query output guide

These results assume a clean run of `schema.sql`, `seed.sql`, then `queries.sql`. Timestamps are generated at execution time, so they are omitted below. Writes report the returned row(s) shown by `RETURNING`.

| Query | Expected result |
|---|---|
| 1–2 | One temporary artisan and one temporary draft listing inserted. |
| 3 | Meera's three products: Banarasi Silk Dupatta, Indigo Cotton Stole, and Zari Embroidered Kurti. |
| 4 | Banarasi Silk Dupatta at ₹2,400; Zari Embroidered Kurti at ₹1,900. |
| 5 | `totalProducts = 3`, `publishedCount = 2`, `draftCount = 1`. |
| 6 | Meera: 3 products, average material-plus-labour cost ₹1,283.33, suggested value ₹4,300. Arjun has only one, so `HAVING` excludes him. |
| 7 | Three published listings: Arjun's Terracotta Table Vase and Meera's Banarasi Silk Dupatta and Zari Embroidered Kurti, with artisan craft shown. |
| 8 | Arjun Patil and Meera Sharma, each with at least one published listing. |
| 9 | No rows for the supplied sample because each suggested price is at least material plus labour cost. |
| 10 | Indigo Cotton Stole row, with its newly saved English AI description. |
| 11 | Printed Cotton Scarf, `isPublished = true`. |
| 12 | One deleted product followed by the temporary artisan row; the cascade would also remove any remaining products for that artisan. |
| 13 | No rows: the vase belongs to Arjun, so it is not visible in Meera's user-scoped query. |

The queries demonstrate actual app operations: registration and listing creation, per-artisan product reads, catalog filters, dashboard counts, business summaries, owner joins, published-item discovery, cost review, saving AI output, publishing, and deletion. Query 13 makes the ownership condition explicit; the API performs an ownership lookup and returns 403 before unauthorized writes.
