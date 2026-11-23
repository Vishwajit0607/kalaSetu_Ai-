-- KalaSetu schema, aligned with server/prisma/schema.prisma.
-- Prisma String IDs are stored as text (with UUID-shaped generated defaults).
CREATE TABLE IF NOT EXISTS "User" (
  "id" TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
  "name" TEXT NOT NULL,
  "email" TEXT NOT NULL UNIQUE,
  "password" TEXT NOT NULL,
  "phone" TEXT,
  "craft" TEXT,
  "location" TEXT,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS "Product" (
  "id" TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
  "userId" TEXT NOT NULL REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  "name" TEXT NOT NULL,
  "category" TEXT NOT NULL,
  "rawDescription" TEXT NOT NULL,
  "aiDescription" TEXT,
  "descriptionHindi" TEXT,
  "descriptionMarathi" TEXT,
  "materialCost" DOUBLE PRECISION NOT NULL,
  "labourCost" DOUBLE PRECISION NOT NULL,
  "suggestedPrice" DOUBLE PRECISION,
  "marketingCaption" TEXT,
  "imageUrl" TEXT,
  "isPublished" BOOLEAN NOT NULL DEFAULT FALSE,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- gen_random_uuid() is built into supported PostgreSQL releases; on older
-- versions enable pgcrypto first: CREATE EXTENSION IF NOT EXISTS pgcrypto;
