-- CreateEnum
CREATE TYPE "order_status" AS ENUM ('pending', 'processing', 'shipped', 'delivered', 'cancelled', 'refunded');

-- CreateEnum
CREATE TYPE "fulfill_type" AS ENUM ('stocked', 'dropship');

-- CreateEnum
CREATE TYPE "payment_status" AS ENUM ('pending', 'paid', 'failed', 'refunded');

-- CreateEnum
CREATE TYPE "shipment_status" AS ENUM ('pending', 'dispatched', 'in_transit', 'delivered', 'returned');

-- CreateEnum
CREATE TYPE "movement_source" AS ENUM ('order', 'adjustment', 'returns', 'manual');

-- CreateEnum
CREATE TYPE "pricing_strategy" AS ENUM ('markup_percent', 'fixed_margin', 'markdown_percent', 'custom_price');

-- CreateEnum
CREATE TYPE "apply_target" AS ENUM ('all', 'stocked', 'dropship', 'category', 'supplier');

-- CreateEnum
CREATE TYPE "po_status" AS ENUM ('draft', 'sent', 'acknowledged', 'received', 'cancelled');

-- CreateEnum
CREATE TYPE "quotation_type" AS ENUM ('procurement', 'customer_order');

-- CreateEnum
CREATE TYPE "quotation_status" AS ENUM ('draft', 'sent', 'responded', 'closed', 'cancelled');

-- CreateEnum
CREATE TYPE "proforma_status" AS ENUM ('draft', 'sent', 'accepted', 'rejected');

-- CreateEnum
CREATE TYPE "invoice_status" AS ENUM ('unpaid', 'paid', 'overdue', 'cancelled');

-- AlterTable
ALTER TABLE "storeInventory" ADD COLUMN     "supplierProductId" INTEGER;

-- CreateTable
CREATE TABLE "supplier_product" (
    "supplierProductId" SERIAL NOT NULL,
    "productName" TEXT NOT NULL,
    "description" TEXT,
    "images" TEXT,
    "sku" TEXT,
    "barcode" TEXT,
    "sellingPrice" DECIMAL(12,2) NOT NULL,
    "buyingPrice" DECIMAL(12,2) NOT NULL,
    "fulfillmentType" "fulfill_type" NOT NULL DEFAULT 'stocked',
    "supplierStock" INTEGER NOT NULL DEFAULT 0,
    "isAvailableAtSupplier" BOOLEAN NOT NULL DEFAULT true,
    "minimumOrderQty" INTEGER NOT NULL DEFAULT 1,
    "leadTimeDays" INTEGER NOT NULL DEFAULT 0,
    "weight" DOUBLE PRECISION,
    "dimensions" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "supplierId" INTEGER NOT NULL,
    "categoryId" INTEGER,
    "unitId" INTEGER,
    "statusId" INTEGER,

    CONSTRAINT "supplier_product_pkey" PRIMARY KEY ("supplierProductId")
);

-- CreateTable
CREATE TABLE "customer" (
    "customerId" SERIAL NOT NULL,
    "firstName" TEXT,
    "lastName" TEXT,
    "email" TEXT NOT NULL,
    "phone" TEXT,
    "address" TEXT,
    "city" TEXT,
    "country" TEXT DEFAULT 'Tanzania',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "customer_pkey" PRIMARY KEY ("customerId")
);

-- CreateTable
CREATE TABLE "order" (
    "orderId" SERIAL NOT NULL,
    "orderRef" TEXT NOT NULL,
    "customerId" INTEGER,
    "totalAmount" DECIMAL(12,2) NOT NULL,
    "currency" TEXT NOT NULL DEFAULT 'TZS',
    "status" "order_status" NOT NULL DEFAULT 'pending',
    "fulfillmentType" "fulfill_type" NOT NULL DEFAULT 'stocked',
    "notes" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "order_pkey" PRIMARY KEY ("orderId")
);

-- CreateTable
CREATE TABLE "order_item" (
    "orderItemId" SERIAL NOT NULL,
    "orderId" INTEGER NOT NULL,
    "inventoryId" INTEGER,
    "supplierProductId" INTEGER,
    "quantity" INTEGER NOT NULL,
    "unitPrice" DECIMAL(12,2) NOT NULL,
    "lineTotal" DECIMAL(12,2) NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "order_item_pkey" PRIMARY KEY ("orderItemId")
);

-- CreateTable
CREATE TABLE "payment" (
    "paymentId" SERIAL NOT NULL,
    "orderId" INTEGER NOT NULL,
    "provider" TEXT NOT NULL DEFAULT 'stripe',
    "providerRef" TEXT,
    "amount" DECIMAL(12,2) NOT NULL,
    "currency" TEXT NOT NULL DEFAULT 'TZS',
    "status" "payment_status" NOT NULL DEFAULT 'pending',
    "paidAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "payment_pkey" PRIMARY KEY ("paymentId")
);

-- CreateTable
CREATE TABLE "shipment" (
    "shipmentId" SERIAL NOT NULL,
    "orderId" INTEGER NOT NULL,
    "carrier" TEXT,
    "trackingCode" TEXT,
    "status" "shipment_status" NOT NULL DEFAULT 'pending',
    "shippedAt" TIMESTAMP(3),
    "deliveredAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "shipment_pkey" PRIMARY KEY ("shipmentId")
);

-- CreateTable
CREATE TABLE "stock_movement" (
    "movementId" SERIAL NOT NULL,
    "inventoryId" INTEGER NOT NULL,
    "delta" INTEGER NOT NULL,
    "reason" TEXT,
    "source" "movement_source" NOT NULL DEFAULT 'manual',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "stock_movement_pkey" PRIMARY KEY ("movementId")
);

-- CreateTable
CREATE TABLE "pricing_model" (
    "pricingModelId" SERIAL NOT NULL,
    "name" TEXT NOT NULL,
    "strategy" "pricing_strategy" NOT NULL DEFAULT 'markup_percent',
    "value" DECIMAL(10,4) NOT NULL,
    "applyTo" "apply_target" NOT NULL DEFAULT 'all',
    "categoryId" INTEGER,
    "supplierId" INTEGER,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "priority" INTEGER NOT NULL DEFAULT 0,
    "description" TEXT,
    "deliveryCost" DECIMAL(12,2),
    "deliveryCostType" TEXT DEFAULT 'per_order',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "pricing_model_pkey" PRIMARY KEY ("pricingModelId")
);

-- CreateTable
CREATE TABLE "quotation" (
    "quotationId" SERIAL NOT NULL,
    "quotationNumber" TEXT NOT NULL,
    "type" "quotation_type" NOT NULL DEFAULT 'procurement',
    "status" "quotation_status" NOT NULL DEFAULT 'draft',
    "orderId" INTEGER,
    "notes" TEXT,
    "validUntil" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "quotation_pkey" PRIMARY KEY ("quotationId")
);

-- CreateTable
CREATE TABLE "quotation_item" (
    "quotationItemId" SERIAL NOT NULL,
    "quotationId" INTEGER NOT NULL,
    "inventoryId" INTEGER,
    "supplierProductId" INTEGER,
    "productName" TEXT NOT NULL,
    "quantity" INTEGER NOT NULL,
    "estimatedUnitCost" DECIMAL(12,2),

    CONSTRAINT "quotation_item_pkey" PRIMARY KEY ("quotationItemId")
);

-- CreateTable
CREATE TABLE "quotation_bid" (
    "bidId" SERIAL NOT NULL,
    "quotationId" INTEGER NOT NULL,
    "supplierId" INTEGER NOT NULL,
    "unitPrice" DECIMAL(12,2) NOT NULL,
    "deliveryCost" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "leadTimeDays" INTEGER NOT NULL DEFAULT 0,
    "validUntil" TIMESTAMP(3),
    "notes" TEXT,
    "isSelected" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "quotation_bid_pkey" PRIMARY KEY ("bidId")
);

-- CreateTable
CREATE TABLE "proforma_invoice" (
    "proformaId" SERIAL NOT NULL,
    "proformaNumber" TEXT NOT NULL,
    "quotationId" INTEGER,
    "supplierId" INTEGER NOT NULL,
    "status" "proforma_status" NOT NULL DEFAULT 'draft',
    "subTotal" DECIMAL(12,2) NOT NULL,
    "deliveryCost" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "totalAmount" DECIMAL(12,2) NOT NULL,
    "validUntil" TIMESTAMP(3),
    "notes" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "proforma_invoice_pkey" PRIMARY KEY ("proformaId")
);

-- CreateTable
CREATE TABLE "proforma_item" (
    "proformaItemId" SERIAL NOT NULL,
    "proformaId" INTEGER NOT NULL,
    "inventoryId" INTEGER,
    "productName" TEXT NOT NULL,
    "quantity" INTEGER NOT NULL,
    "unitCost" DECIMAL(12,2) NOT NULL,
    "lineTotal" DECIMAL(12,2) NOT NULL,

    CONSTRAINT "proforma_item_pkey" PRIMARY KEY ("proformaItemId")
);

-- CreateTable
CREATE TABLE "purchase_order" (
    "purchaseOrderId" SERIAL NOT NULL,
    "poNumber" TEXT NOT NULL,
    "supplierId" INTEGER NOT NULL,
    "proformaId" INTEGER,
    "orderId" INTEGER,
    "status" "po_status" NOT NULL DEFAULT 'draft',
    "subTotal" DECIMAL(12,2),
    "deliveryCost" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "totalAmount" DECIMAL(12,2),
    "notes" TEXT,
    "expectedDate" TIMESTAMP(3),
    "receivedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "purchase_order_pkey" PRIMARY KEY ("purchaseOrderId")
);

-- CreateTable
CREATE TABLE "invoice" (
    "invoiceId" SERIAL NOT NULL,
    "invoiceNumber" TEXT NOT NULL,
    "purchaseOrderId" INTEGER NOT NULL,
    "supplierId" INTEGER NOT NULL,
    "subTotal" DECIMAL(12,2) NOT NULL,
    "deliveryCost" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "totalAmount" DECIMAL(12,2) NOT NULL,
    "status" "invoice_status" NOT NULL DEFAULT 'unpaid',
    "dueDate" TIMESTAMP(3),
    "paidAt" TIMESTAMP(3),
    "notes" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "invoice_pkey" PRIMARY KEY ("invoiceId")
);

-- CreateTable
CREATE TABLE "purchase_order_item" (
    "poItemId" SERIAL NOT NULL,
    "purchaseOrderId" INTEGER NOT NULL,
    "inventoryId" INTEGER,
    "productName" TEXT NOT NULL,
    "quantity" INTEGER NOT NULL,
    "unitCost" DECIMAL(12,2) NOT NULL,
    "lineTotal" DECIMAL(12,2) NOT NULL,
    "receivedQty" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "purchase_order_item_pkey" PRIMARY KEY ("poItemId")
);

-- CreateIndex
CREATE UNIQUE INDEX "supplier_product_sku_key" ON "supplier_product"("sku");

-- CreateIndex
CREATE UNIQUE INDEX "customer_email_key" ON "customer"("email");

-- CreateIndex
CREATE UNIQUE INDEX "order_orderRef_key" ON "order"("orderRef");

-- CreateIndex
CREATE UNIQUE INDEX "payment_orderId_key" ON "payment"("orderId");

-- CreateIndex
CREATE UNIQUE INDEX "payment_providerRef_key" ON "payment"("providerRef");

-- CreateIndex
CREATE UNIQUE INDEX "shipment_orderId_key" ON "shipment"("orderId");

-- CreateIndex
CREATE UNIQUE INDEX "quotation_quotationNumber_key" ON "quotation"("quotationNumber");

-- CreateIndex
CREATE UNIQUE INDEX "proforma_invoice_proformaNumber_key" ON "proforma_invoice"("proformaNumber");

-- CreateIndex
CREATE UNIQUE INDEX "purchase_order_poNumber_key" ON "purchase_order"("poNumber");

-- CreateIndex
CREATE UNIQUE INDEX "purchase_order_proformaId_key" ON "purchase_order"("proformaId");

-- CreateIndex
CREATE UNIQUE INDEX "invoice_invoiceNumber_key" ON "invoice"("invoiceNumber");

-- CreateIndex
CREATE UNIQUE INDEX "invoice_purchaseOrderId_key" ON "invoice"("purchaseOrderId");

-- AddForeignKey
ALTER TABLE "storeInventory" ADD CONSTRAINT "storeInventory_supplierProductId_fkey" FOREIGN KEY ("supplierProductId") REFERENCES "supplier_product"("supplierProductId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "supplier_product" ADD CONSTRAINT "supplier_product_supplierId_fkey" FOREIGN KEY ("supplierId") REFERENCES "supplier"("supplierId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "supplier_product" ADD CONSTRAINT "supplier_product_categoryId_fkey" FOREIGN KEY ("categoryId") REFERENCES "productCategory"("categoryId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "supplier_product" ADD CONSTRAINT "supplier_product_unitId_fkey" FOREIGN KEY ("unitId") REFERENCES "unitgroups"("unitId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "supplier_product" ADD CONSTRAINT "supplier_product_statusId_fkey" FOREIGN KEY ("statusId") REFERENCES "status"("statusId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "order" ADD CONSTRAINT "order_customerId_fkey" FOREIGN KEY ("customerId") REFERENCES "customer"("customerId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "order_item" ADD CONSTRAINT "order_item_orderId_fkey" FOREIGN KEY ("orderId") REFERENCES "order"("orderId") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "order_item" ADD CONSTRAINT "order_item_inventoryId_fkey" FOREIGN KEY ("inventoryId") REFERENCES "storeInventory"("inventoryId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "order_item" ADD CONSTRAINT "order_item_supplierProductId_fkey" FOREIGN KEY ("supplierProductId") REFERENCES "supplier_product"("supplierProductId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "payment" ADD CONSTRAINT "payment_orderId_fkey" FOREIGN KEY ("orderId") REFERENCES "order"("orderId") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "shipment" ADD CONSTRAINT "shipment_orderId_fkey" FOREIGN KEY ("orderId") REFERENCES "order"("orderId") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "stock_movement" ADD CONSTRAINT "stock_movement_inventoryId_fkey" FOREIGN KEY ("inventoryId") REFERENCES "storeInventory"("inventoryId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pricing_model" ADD CONSTRAINT "pricing_model_categoryId_fkey" FOREIGN KEY ("categoryId") REFERENCES "productCategory"("categoryId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pricing_model" ADD CONSTRAINT "pricing_model_supplierId_fkey" FOREIGN KEY ("supplierId") REFERENCES "supplier"("supplierId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "quotation" ADD CONSTRAINT "quotation_orderId_fkey" FOREIGN KEY ("orderId") REFERENCES "order"("orderId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "quotation_item" ADD CONSTRAINT "quotation_item_quotationId_fkey" FOREIGN KEY ("quotationId") REFERENCES "quotation"("quotationId") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "quotation_item" ADD CONSTRAINT "quotation_item_inventoryId_fkey" FOREIGN KEY ("inventoryId") REFERENCES "storeInventory"("inventoryId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "quotation_item" ADD CONSTRAINT "quotation_item_supplierProductId_fkey" FOREIGN KEY ("supplierProductId") REFERENCES "supplier_product"("supplierProductId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "quotation_bid" ADD CONSTRAINT "quotation_bid_quotationId_fkey" FOREIGN KEY ("quotationId") REFERENCES "quotation"("quotationId") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "quotation_bid" ADD CONSTRAINT "quotation_bid_supplierId_fkey" FOREIGN KEY ("supplierId") REFERENCES "supplier"("supplierId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "proforma_invoice" ADD CONSTRAINT "proforma_invoice_quotationId_fkey" FOREIGN KEY ("quotationId") REFERENCES "quotation"("quotationId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "proforma_invoice" ADD CONSTRAINT "proforma_invoice_supplierId_fkey" FOREIGN KEY ("supplierId") REFERENCES "supplier"("supplierId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "proforma_item" ADD CONSTRAINT "proforma_item_proformaId_fkey" FOREIGN KEY ("proformaId") REFERENCES "proforma_invoice"("proformaId") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "proforma_item" ADD CONSTRAINT "proforma_item_inventoryId_fkey" FOREIGN KEY ("inventoryId") REFERENCES "storeInventory"("inventoryId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "purchase_order" ADD CONSTRAINT "purchase_order_supplierId_fkey" FOREIGN KEY ("supplierId") REFERENCES "supplier"("supplierId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "purchase_order" ADD CONSTRAINT "purchase_order_proformaId_fkey" FOREIGN KEY ("proformaId") REFERENCES "proforma_invoice"("proformaId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "purchase_order" ADD CONSTRAINT "purchase_order_orderId_fkey" FOREIGN KEY ("orderId") REFERENCES "order"("orderId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "invoice" ADD CONSTRAINT "invoice_purchaseOrderId_fkey" FOREIGN KEY ("purchaseOrderId") REFERENCES "purchase_order"("purchaseOrderId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "invoice" ADD CONSTRAINT "invoice_supplierId_fkey" FOREIGN KEY ("supplierId") REFERENCES "supplier"("supplierId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "purchase_order_item" ADD CONSTRAINT "purchase_order_item_purchaseOrderId_fkey" FOREIGN KEY ("purchaseOrderId") REFERENCES "purchase_order"("purchaseOrderId") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "purchase_order_item" ADD CONSTRAINT "purchase_order_item_inventoryId_fkey" FOREIGN KEY ("inventoryId") REFERENCES "storeInventory"("inventoryId") ON DELETE SET NULL ON UPDATE CASCADE;
