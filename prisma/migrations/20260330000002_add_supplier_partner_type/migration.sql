-- CreateEnum (safe: only if it doesn't exist)
DO $$ BEGIN
  CREATE TYPE "partner_type" AS ENUM ('supplier', 'manufacturer');
EXCEPTION
  WHEN duplicate_object THEN NULL;
END $$;

-- AlterTable: add partnerType column with default
ALTER TABLE "supplier"
  ADD COLUMN IF NOT EXISTS "partnerType" "partner_type" NOT NULL DEFAULT 'supplier';
