# KalaSetu database engineering

This folder contains the database design and runnable PostgreSQL examples for KalaSetu, an artisan catalog and AI-assisted listing workspace. The running app uses PostgreSQL through Prisma; `server/prisma/schema.prisma` is the source of truth for the application schema. The SQL here mirrors that model so the design and query examples can also be studied directly in `psql`.

## Selection and fit

PostgreSQL is a good fit because the core data is structured and relational: each artisan has an account and owns zero or more products. Foreign keys and unique constraints protect ownership and account identity; joins and aggregates support the artisan dashboard. AI-generated descriptions, translations, captions, and price suggestions are optional fields on their product, so they do not require a separate document store. PostgreSQL also supports transactional writes and growth through indexes and managed database scaling.

## Relationship diagram

```mermaid
erDiagram
    USER ||--o{ PRODUCT : owns
    USER {
        string id PK
        string name
        string email UK
        string password
        string phone
        string craft
        string location
        datetime createdAt
    }
    PRODUCT {
        string id PK
        string userId FK
        string name
        string category
        string rawDescription
        string aiDescription
        string descriptionHindi
        string descriptionMarathi
        float materialCost
        float labourCost
        float suggestedPrice
        string marketingCaption
        string imageUrl
        boolean isPublished
        datetime createdAt
        datetime updatedAt
    }
```

There is one one-to-many relationship: a user owns many products, and every product belongs to exactly one user. There is no one-to-one or many-to-many relationship in the current feature set. Buyer accounts, orders, payments, and inventory are outside the implemented product scope, so those entities are not invented here.

## Normalization and dependencies

The main functional dependencies are `User.id → name, email, password, phone, craft, location, createdAt`, `User.email → id, name, password, phone, craft, location, createdAt` (email is unique), and `Product.id → userId, name, category, rawDescription, generated fields, costs, publication state, timestamps`.

- **1NF:** each column stores one value; product translations are separate scalar columns and each row represents one user or one product. Repeating product lists are not stored inside a user row.
- **2NF:** both tables use a single-column primary key, so every non-key field depends on the whole key. No partial dependency exists.
- **3NF:** product rows store `userId`, not copied user name/email; artisan profile changes therefore happen in one place. Product attributes and generated copy depend on the product key, not on another non-key attribute. Email is a candidate key protected by uniqueness.

The resulting schema has no repeating groups, partial key dependencies, or transitive user-profile dependencies. It avoids update anomalies such as changing an artisan's name on every product row. The database stores monetary values as Prisma `Float`/PostgreSQL `double precision` to match the currently running app. For production accounting or exact currency arithmetic, migrate costs and suggested prices to `Decimal`/`numeric(12,2)` together with API parsing and tests.

## Schema and records

- [`schema.sql`](schema.sql): readable DDL matching the Prisma models.
- [`seed.sql`](seed.sql): two sample artisan accounts and four sample listings; rerunnable by fixed IDs.
- [`queries.sql`](queries.sql): project-specific examples covering creation, reads, filters, aggregates, grouping, joins, update, delete, and a subquery.
- [`EXPECTED_OUTPUTS.md`](EXPECTED_OUTPUTS.md): expected result summaries for the read queries and what each write changes.

Run against a local database configured by `server/.env` (`DATABASE_URL`):

```sh
psql "$DATABASE_URL" -f db/schema.sql
psql "$DATABASE_URL" -f db/seed.sql
psql "$DATABASE_URL" -f db/queries.sql
```

The write examples use reserved `demo-*` sample IDs and are intended for a disposable class database. Re-run the seed to restore its initial records.

## Application integration evidence

The database is actively used by the backend, not just described in SQL:

- `server/prisma/schema.prisma` defines PostgreSQL `User` and `Product`, the unique email, UUID defaults, and cascading foreign key.
- `server/services/authService.js` inserts users and retrieves an account by unique email for registration/login.
- `server/services/productService.js` lists, creates, retrieves, updates, and deletes products, with ownership checks on individual records.
- `server/controllers/dashboardController.js` runs counts and fetches the latest five owned products for dashboard stats.
- `server/services/aiService.js` saves generated descriptions, translations, pricing suggestions, and captions on owned products.

Client requests travel as JSON over HTTP to Express. Authentication middleware verifies the bearer JWT, services/controllers use Prisma Client to issue SQL to PostgreSQL, and Express returns JSON to the client. API validators reject missing/invalid names, categories, descriptions, and negative costs; the database also protects primary keys, unique emails, and product ownership. Product reads and writes are always scoped to the authenticated artisan.

## Index and scale notes

The primary keys and unique email already have indexes. Product listing and dashboard reads filter by `userId` and sort by `createdAt`; a composite index on `(userId, createdAt)` is the main next index as the catalog grows. Add it through a Prisma migration after observing query plans and production volume. PostgreSQL can scale initially with a managed instance, connection pooling, backups, and indexed user-scoped queries; partitioning is unnecessary at the current project scale.

## Limitations in current implementation

The schema currently has no database `CHECK` constraints for nonnegative costs, and Prisma `Float` is approximate for currency. The API validator handles negative input today. A future migration can add `CHECK ("materialCost" >= 0)` and `CHECK ("labourCost" >= 0)` and move prices to decimal. Unique email handles duplicate accounts at storage level; the API should translate a Prisma unique-conflict response into a friendly duplicate-email response.
