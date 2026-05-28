-- CreateEnum
CREATE TYPE "store_type" AS ENUM ('real', 'virtual');

-- AlterEnum
ALTER TYPE "apply_target" ADD VALUE 'product_group';

-- DropForeignKey
ALTER TABLE "approval_level" DROP CONSTRAINT "approval_level_policyId_fkey";

-- AlterTable
ALTER TABLE "approval_policy" ALTER COLUMN "updatedAt" DROP DEFAULT;

-- AlterTable
ALTER TABLE "invoice" ALTER COLUMN "status" SET DEFAULT 'draft';

-- AlterTable
ALTER TABLE "store" ADD COLUMN     "storeType" "store_type" NOT NULL DEFAULT 'real',
ADD COLUMN     "virtualLocation" TEXT;

-- CreateTable
CREATE TABLE "content_unit" (
    "id" SERIAL NOT NULL,
    "code" TEXT NOT NULL,
    "label" TEXT NOT NULL,
    "category" TEXT NOT NULL,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "content_unit_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pricing_model_product" (
    "id" SERIAL NOT NULL,
    "pricingModelId" INTEGER NOT NULL,
    "inventoryId" INTEGER,
    "supplierProductId" INTEGER,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "pricing_model_product_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "notification_log" (
    "id" SERIAL NOT NULL,
    "event" TEXT NOT NULL,
    "channel" TEXT NOT NULL,
    "recipient" TEXT NOT NULL,
    "recipientType" TEXT NOT NULL,
    "orderId" INTEGER,
    "orderRef" TEXT,
    "status" TEXT NOT NULL DEFAULT 'pending',
    "attempts" INTEGER NOT NULL DEFAULT 0,
    "lastError" TEXT,
    "metadata" JSONB,
    "sentAt" TIMESTAMP(3),
    "nextRetryAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "notification_log_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "notification_config" (
    "id" SERIAL NOT NULL,
    "event" TEXT NOT NULL,
    "enableEmail" BOOLEAN NOT NULL DEFAULT true,
    "enableWhatsApp" BOOLEAN NOT NULL DEFAULT true,
    "companyEmails" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "adminEmails" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "notes" TEXT,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "notification_config_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "content_unit_code_key" ON "content_unit"("code");

-- CreateIndex
CREATE UNIQUE INDEX "pricing_model_product_pricingModelId_inventoryId_key" ON "pricing_model_product"("pricingModelId", "inventoryId");

-- CreateIndex
CREATE UNIQUE INDEX "pricing_model_product_pricingModelId_supplierProductId_key" ON "pricing_model_product"("pricingModelId", "supplierProductId");

-- CreateIndex
CREATE INDEX "notification_log_orderId_idx" ON "notification_log"("orderId");

-- CreateIndex
CREATE INDEX "notification_log_status_nextRetryAt_idx" ON "notification_log"("status", "nextRetryAt");

-- CreateIndex
CREATE INDEX "notification_log_event_createdAt_idx" ON "notification_log"("event", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "notification_config_event_key" ON "notification_config"("event");

-- AddForeignKey
ALTER TABLE "pricing_model_product" ADD CONSTRAINT "pricing_model_product_pricingModelId_fkey" FOREIGN KEY ("pricingModelId") REFERENCES "pricing_model"("pricingModelId") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pricing_model_product" ADD CONSTRAINT "pricing_model_product_inventoryId_fkey" FOREIGN KEY ("inventoryId") REFERENCES "storeInventory"("inventoryId") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pricing_model_product" ADD CONSTRAINT "pricing_model_product_supplierProductId_fkey" FOREIGN KEY ("supplierProductId") REFERENCES "supplier_product"("supplierProductId") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "approval_level" ADD CONSTRAINT "approval_level_policyId_fkey" FOREIGN KEY ("policyId") REFERENCES "approval_policy"("policyId") ON DELETE CASCADE ON UPDATE CASCADE;
