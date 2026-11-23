-- KalaSetu use cases. Run after schema.sql and seed.sql in a disposable DB.

-- 1. Create a new artisan account (registration persistence example).
INSERT INTO "User" ("id", "name", "email", "password", "craft", "location")
VALUES ('demo-user-test', 'Kavya Rao', 'kavya.demo@example.test', 'DEMO_ONLY_NOT_A_LOGIN_HASH', 'Block printing', 'Jaipur, Rajasthan');

-- 2. Add a draft listing for that artisan.
INSERT INTO "Product" ("id", "userId", "name", "category", "rawDescription", "materialCost", "labourCost")
VALUES ('demo-product-test', 'demo-user-test', 'Printed Cotton Scarf', 'Textile', 'Hand block-printed cotton scarf in natural dyes.', 350, 275);

-- 3. Fetch the signed-in artisan's catalog, newest listings first.
SELECT "id", "name", "category", "isPublished", "createdAt"
FROM "Product" WHERE "userId" = 'demo-user-meera'
ORDER BY "createdAt" DESC, "id";

-- 4. Find published textile products with an AI suggested price.
SELECT "name", "suggestedPrice"
FROM "Product"
WHERE "userId" = 'demo-user-meera' AND "category" = 'Textile'
  AND "isPublished" = TRUE AND "suggestedPrice" IS NOT NULL
ORDER BY "suggestedPrice" DESC;

-- 5. Dashboard counts for one artisan (total, published, and drafts).
SELECT COUNT(*) AS "totalProducts",
       COUNT(*) FILTER (WHERE "isPublished") AS "publishedCount",
       COUNT(*) FILTER (WHERE NOT "isPublished") AS "draftCount"
FROM "Product" WHERE "userId" = 'demo-user-meera';

-- 6. Average full cost and total suggested value by artisan.
SELECT u."name", COUNT(p."id") AS "productCount",
       ROUND(AVG(p."materialCost" + p."labourCost")::numeric, 2) AS "avgCost",
       ROUND(SUM(p."suggestedPrice")::numeric, 2) AS "suggestedValue"
FROM "User" u JOIN "Product" p ON p."userId" = u."id"
GROUP BY u."id", u."name"
HAVING COUNT(p."id") >= 2
ORDER BY "productCount" DESC, u."name";

-- 7. JOIN products to their artisan profile for an owner-facing catalog view.
SELECT u."name" AS "artisan", u."craft", p."name" AS "product", p."category", p."isPublished"
FROM "User" u JOIN "Product" p ON p."userId" = u."id"
WHERE p."isPublished" = TRUE
ORDER BY u."name", p."name";

-- 8. Correlated subquery: artisans with at least one published listing.
SELECT u."name", u."email"
FROM "User" u
WHERE EXISTS (SELECT 1 FROM "Product" p WHERE p."userId" = u."id" AND p."isPublished")
ORDER BY u."name";

-- 9. Show products whose listed price is below material + labour cost.
SELECT "name", "suggestedPrice", ("materialCost" + "labourCost") AS "minimumCost"
FROM "Product"
WHERE "suggestedPrice" IS NOT NULL AND "suggestedPrice" < "materialCost" + "labourCost";

-- 10. Save an AI description result for a product, scoped to its owner.
UPDATE "Product" SET "aiDescription" = 'A soft cotton stole, hand dyed in rich indigo by a skilled artisan.', "updatedAt" = CURRENT_TIMESTAMP
WHERE "id" = 'demo-product-stole' AND "userId" = 'demo-user-meera'
RETURNING "id", "name", "aiDescription";

-- 11. Publish the new sample listing (the API applies the same ownership rule).
UPDATE "Product" SET "isPublished" = TRUE, "updatedAt" = CURRENT_TIMESTAMP
WHERE "id" = 'demo-product-test' AND "userId" = 'demo-user-test'
RETURNING "name", "isPublished";

-- 12. Remove the temporary listing, then its temporary artisan account.
DELETE FROM "Product" WHERE "id" = 'demo-product-test' AND "userId" = 'demo-user-test'
RETURNING "id", "name";
DELETE FROM "User" WHERE "id" = 'demo-user-test' RETURNING "id", "email";

-- 13. Ownership safety check: this returns zero rows for another artisan's ID.
SELECT "id", "name" FROM "Product"
WHERE "id" = 'demo-product-vase' AND "userId" = 'demo-user-meera';
