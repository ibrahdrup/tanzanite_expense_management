-- Add packaging/measurement fields to storeInventory
ALTER TABLE "storeInventory"
  ADD COLUMN IF NOT EXISTS "contentValue"   DOUBLE PRECISION,
  ADD COLUMN IF NOT EXISTS "contentUnit"    TEXT,
  ADD COLUMN IF NOT EXISTS "unitsPerPack"   INTEGER,
  ADD COLUMN IF NOT EXISTS "packsPerCarton" INTEGER,
  ADD COLUMN IF NOT EXISTS "salesUnit"      TEXT,
  ADD COLUMN IF NOT EXISTS "purchaseUnit"   TEXT,
  ADD COLUMN IF NOT EXISTS "packagingLabel" TEXT;

-- Add packaging/measurement fields to supplier_product
ALTER TABLE "supplier_product"
  ADD COLUMN IF NOT EXISTS "contentValue"   DOUBLE PRECISION,
  ADD COLUMN IF NOT EXISTS "contentUnit"    TEXT,
  ADD COLUMN IF NOT EXISTS "unitsPerPack"   INTEGER,
  ADD COLUMN IF NOT EXISTS "packsPerCarton" INTEGER,
  ADD COLUMN IF NOT EXISTS "salesUnit"      TEXT,
  ADD COLUMN IF NOT EXISTS "purchaseUnit"   TEXT,
  ADD COLUMN IF NOT EXISTS "packagingLabel" TEXT;
