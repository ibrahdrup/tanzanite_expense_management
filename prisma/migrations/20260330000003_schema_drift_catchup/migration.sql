-- CreateEnum
CREATE TYPE "fallback_payment_method" AS ENUM ('bank_transfer', 'mobile_money', 'cash', 'cheque');

-- CreateEnum
CREATE TYPE "fallback_payment_status" AS ENUM ('submitted', 'under_review', 'confirmed', 'rejected');

-- CreateEnum
CREATE TYPE "customer_type" AS ENUM ('retail', 'wholesale');

-- CreateEnum
CREATE TYPE "product_type" AS ENUM ('stocked', 'dropship');

-- CreateEnum
CREATE TYPE "order_item_status" AS ENUM ('pending', 'reserved', 'processing', 'packed', 'dispatched', 'awaiting_supplier_reassignment', 'supplier_assigned', 'supplier_confirmed', 'supplier_processing', 'supplier_shipped', 'delivered', 'cancelled');

-- CreateEnum
CREATE TYPE "payment_provider" AS ENUM ('stripe', 'selcom', 'mobile_money', 'bank_transfer', 'cash', 'cheque');

-- CreateEnum
CREATE TYPE "payment_method" AS ENUM ('card', 'mobile_money', 'paypal', 'wallet', 'bank_transfer', 'cash', 'manual');

-- CreateEnum
CREATE TYPE "payment_status2" AS ENUM ('pending', 'processing', 'succeeded', 'failed', 'cancelled', 'refunded', 'expired', 'unconfirmed', 'awaiting_manual_confirmation', 'confirmed');

-- CreateEnum
CREATE TYPE "order_source" AS ENUM ('website', 'whatsapp', 'admin', 'api');

-- CreateEnum
CREATE TYPE "order_channel" AS ENUM ('checkout', 'whatsapp', 'direct');

-- CreateEnum
CREATE TYPE "communication_status" AS ENUM ('not_sent', 'sent_to_whatsapp', 'confirmed_on_whatsapp');

-- CreateEnum
CREATE TYPE "procurement_status" AS ENUM ('draft', 'rfq_sent', 'quotes_received', 'supplier_selected', 'proforma_issued', 'approved', 'po_issued', 'supplier_confirmed', 'in_transit', 'delivered', 'under_inspection', 'stock_accepted', 'posted', 'cancelled', 'rejected');

-- CreateEnum
CREATE TYPE "procurement_type" AS ENUM ('standard', 'urgent', 'dropship', 'consignment');

-- CreateEnum
CREATE TYPE "priority_level" AS ENUM ('low', 'medium', 'high', 'critical');

-- CreateEnum
CREATE TYPE "stock_tx_type" AS ENUM ('procurement_receipt', 'po_receipt', 'order_reservation', 'order_deduction', 'order_reservation_release', 'order_return', 'disposal', 'adjustment_in', 'adjustment_out', 'transfer_in', 'transfer_out', 'correction', 'opening_balance');

-- CreateEnum
CREATE TYPE "disposal_status" AS ENUM ('draft', 'pending_review', 'approved', 'rejected', 'executing', 'executed', 'reported');

-- CreateEnum
CREATE TYPE "disposal_reason" AS ENUM ('expired', 'damaged', 'obsolete', 'quality_failure', 'theft_loss', 'other');

-- CreateEnum
CREATE TYPE "adjustment_status" AS ENUM ('draft', 'pending_approval', 'approved', 'rejected', 'applied');

-- CreateEnum
CREATE TYPE "adjustment_type" AS ENUM ('correction', 'write_off', 'write_on', 'transfer', 'return_adjustment');

-- CreateEnum
CREATE TYPE "deletion_status" AS ENUM ('pending', 'safety_check_passed', 'safety_check_failed', 'approved', 'rejected', 'executed');

-- CreateEnum
CREATE TYPE "approval_entity" AS ENUM ('procurement_request', 'supplier_selection', 'proforma_approval', 'inventory_adjustment', 'inventory_disposal', 'inventory_deletion', 'order_rfq', 'order_request', 'price_change');

-- CreateEnum
CREATE TYPE "order_request_status" AS ENUM ('initiated', 'rfq_sent', 'quoted', 'proforma_issued', 'customer_approved', 'payment_pending', 'payment_confirmed', 'order_created', 'fulfillment', 'delivered', 'completed', 'cancelled');

-- CreateEnum
CREATE TYPE "approval_status" AS ENUM ('pending', 'approved', 'rejected', 'escalated', 'expired');

-- CreateEnum
CREATE TYPE "fulfillment_status" AS ENUM ('pending', 'items_reserved', 'picking', 'packing', 'ready_for_dispatch', 'dispatched', 'in_transit', 'delivered', 'failed', 'partial', 'supplier_assigned', 'supplier_confirmed', 'supplier_processing', 'supplier_shipped');

-- CreateEnum
CREATE TYPE "fulfillment_stage" AS ENUM ('initiated', 'items_reserved', 'picking_started', 'picking_complete', 'packing_complete', 'dispatched', 'in_transit', 'delivered', 'delivery_confirmed', 'supplier_assigned', 'supplier_confirmed', 'supplier_processing', 'supplier_shipped', 'supplier_rejected');

-- CreateEnum
CREATE TYPE "wf_approval_status" AS ENUM ('pending', 'approved', 'rejected', 'expired');

-- CreateEnum
CREATE TYPE "product_request_status" AS ENUM ('draft', 'validation', 'supplier_linkage', 'pricing_review', 'approval', 'activation', 'rejected');

-- CreateEnum
CREATE TYPE "inventory_request_type" AS ENUM ('new_item', 'new_batch', 'correction');

-- CreateEnum
CREATE TYPE "inventory_request_status" AS ENUM ('draft', 'in_procurement', 'in_adjustment', 'completed', 'cancelled');

-- CreateEnum
CREATE TYPE "inventory_edit_type" AS ENUM ('edit_metadata', 'adjustment', 'new_batch', 'edit_review');

-- CreateEnum
CREATE TYPE "inventory_edit_status" AS ENUM ('pending', 'in_workflow', 'pending_approval', 'approved', 'applied', 'rejected', 'cancelled');

-- CreateEnum
CREATE TYPE "delivery_mode" AS ENUM ('supplier_delivery', 'kemet_delivery', 'third_party_delivery', 'pickup');

-- AlterEnum
-- This migration adds more than one value to an enum.
-- With PostgreSQL versions 11 and earlier, this is not possible
-- in a single migration. This can be worked around by creating
-- multiple migrations, each migration adding only one value to
-- the enum.

ALTER TYPE "invoice_status" ADD VALUE IF NOT EXISTS 'draft';
ALTER TYPE "invoice_status" ADD VALUE IF NOT EXISTS 'partially_paid';

-- AlterEnum
-- This migration adds more than one value to an enum.
-- With PostgreSQL versions 11 and earlier, this is not possible
-- in a single migration. This can be worked around by creating
-- multiple migrations, each migration adding only one value to
-- the enum.


ALTER TYPE "order_status" ADD VALUE 'confirmed';
ALTER TYPE "order_status" ADD VALUE 'payment_pending';
ALTER TYPE "order_status" ADD VALUE 'payment_failed';
ALTER TYPE "order_status" ADD VALUE 'awaiting_payment_retry';
ALTER TYPE "order_status" ADD VALUE 'awaiting_manual_payment_confirmation';
ALTER TYPE "order_status" ADD VALUE 'paid';
ALTER TYPE "order_status" ADD VALUE 'awaiting_fulfillment';
ALTER TYPE "order_status" ADD VALUE 'packed';
ALTER TYPE "order_status" ADD VALUE 'dispatched';
ALTER TYPE "order_status" ADD VALUE 'awaiting_supplier_reassignment';
ALTER TYPE "order_status" ADD VALUE 'supplier_assigned';
ALTER TYPE "order_status" ADD VALUE 'supplier_confirmed';
ALTER TYPE "order_status" ADD VALUE 'supplier_processing';
ALTER TYPE "order_status" ADD VALUE 'supplier_shipped';
ALTER TYPE "order_status" ADD VALUE 'awaiting_delivery_assignment';
ALTER TYPE "order_status" ADD VALUE 'delivery_scheduled';
ALTER TYPE "order_status" ADD VALUE 'in_transit';
ALTER TYPE "order_status" ADD VALUE 'completed';
ALTER TYPE "order_status" ADD VALUE 'ready_for_delivery';
ALTER TYPE "order_status" ADD VALUE 'out_for_delivery';

-- AlterEnum
-- This migration adds more than one value to an enum.
-- With PostgreSQL versions 11 and earlier, this is not possible
-- in a single migration. This can be worked around by creating
-- multiple migrations, each migration adding only one value to
-- the enum.


ALTER TYPE "po_status" ADD VALUE 'in_delivery';
ALTER TYPE "po_status" ADD VALUE 'receiving';
ALTER TYPE "po_status" ADD VALUE 'under_inspection';
ALTER TYPE "po_status" ADD VALUE 'stock_posted';

-- AlterEnum
-- This migration adds more than one value to an enum.
-- With PostgreSQL versions 11 and earlier, this is not possible
-- in a single migration. This can be worked around by creating
-- multiple migrations, each migration adding only one value to
-- the enum.


ALTER TYPE "quotation_status" ADD VALUE 'bidding';
ALTER TYPE "quotation_status" ADD VALUE 'awarded';
ALTER TYPE "quotation_status" ADD VALUE 'converted';

-- DropIndex
DROP INDEX "pricing_model_deletedAt_idx";

-- AlterTable
ALTER TABLE "batch" ADD COLUMN     "deletedAt" TIMESTAMP(3);

-- AlterTable
ALTER TABLE "customer" ADD COLUMN     "companyName" TEXT,
ADD COLUMN     "customerType" "customer_type" NOT NULL DEFAULT 'retail',
ADD COLUMN     "deletedAt" TIMESTAMP(3),
ADD COLUMN     "isWholesaleApproved" BOOLEAN NOT NULL DEFAULT false,
ADD COLUMN     "taxId" TEXT,
ADD COLUMN     "wholesaleNotes" TEXT;

-- AlterTable
ALTER TABLE "invoice" ADD COLUMN     "createdById" INTEGER,
ADD COLUMN     "currency" TEXT NOT NULL DEFAULT 'TZS',
ADD COLUMN     "deletedAt" TIMESTAMP(3),
ADD COLUMN     "invoiceRef" TEXT,
ADD COLUMN     "issuedAt" TIMESTAMP(3),
ADD COLUMN     "receivedAt" TIMESTAMP(3),
ADD COLUMN     "tax" DECIMAL(12,2) NOT NULL DEFAULT 0;
-- ALTER COLUMN "status" SET DEFAULT 'draft';

-- AlterTable
ALTER TABLE "order" ADD COLUMN     "appliedPricingBreakdown" JSONB,
ADD COLUMN     "baseCost" DECIMAL(12,2),
ADD COLUMN     "channel" "order_channel" NOT NULL DEFAULT 'checkout',
ADD COLUMN     "communicationStatus" "communication_status" NOT NULL DEFAULT 'not_sent',
ADD COLUMN     "customerType" "customer_type" NOT NULL DEFAULT 'retail',
ADD COLUMN     "cutoffRuleId" INTEGER,
ADD COLUMN     "deliveryCostSource" TEXT,
ADD COLUMN     "deliveryDate" TIMESTAMP(3),
ADD COLUMN     "deliveryMode" "delivery_mode",
ADD COLUMN     "discountAmount" DECIMAL(12,2) DEFAULT 0,
ADD COLUMN     "itemSubTotal" DECIMAL(12,2),
ADD COLUMN     "platformFee" DECIMAL(12,2),
ADD COLUMN     "pricingConfigId" INTEGER,
ADD COLUMN     "pricingLockedAt" TIMESTAMP(3),
ADD COLUMN     "profitAmount" DECIMAL(12,2),
ADD COLUMN     "shippingFee" DECIMAL(12,2),
ADD COLUMN     "source" "order_source" NOT NULL DEFAULT 'website',
ADD COLUMN     "taxAmount" DECIMAL(12,2) DEFAULT 0,
ADD COLUMN     "transportCost" DECIMAL(12,2);

-- AlterTable
ALTER TABLE "order_item" ADD COLUMN     "baseCost" DECIMAL(12,2),
ADD COLUMN     "costPrice" DECIMAL(12,2),
ADD COLUMN     "deliveryMode" "delivery_mode",
ADD COLUMN     "fulfillmentNotes" TEXT,
ADD COLUMN     "platformFeeAmount" DECIMAL(12,2),
ADD COLUMN     "productType" "product_type" NOT NULL DEFAULT 'stocked',
ADD COLUMN     "profitAmount" DECIMAL(12,2),
ADD COLUMN     "resolvedSupplierId" INTEGER,
ADD COLUMN     "resolvedSupplierName" TEXT,
ADD COLUMN     "status" "order_item_status" NOT NULL DEFAULT 'pending',
ADD COLUMN     "supplierRejectionReason" TEXT,
ADD COLUMN     "supplierResolutionStatus" TEXT,
ADD COLUMN     "transportMarginAmount" DECIMAL(12,2);

-- AlterTable
ALTER TABLE "productCategory" ADD COLUMN     "deletedAt" TIMESTAMP(3);

-- AlterTable
ALTER TABLE "proforma_invoice" ADD COLUMN     "deletedAt" TIMESTAMP(3);

-- AlterTable
ALTER TABLE "purchase_order" ADD COLUMN     "deletedAt" TIMESTAMP(3),
ADD COLUMN     "deliveredAt" TIMESTAMP(3),
ADD COLUMN     "deliveryNotes" TEXT,
ADD COLUMN     "inspectedAt" TIMESTAMP(3),
ADD COLUMN     "inspectionNotes" TEXT,
ADD COLUMN     "postedAt" TIMESTAMP(3),
ADD COLUMN     "receivingNotes" TEXT;

-- AlterTable
ALTER TABLE "purchase_order_item" ADD COLUMN     "acceptedQty" INTEGER NOT NULL DEFAULT 0,
ADD COLUMN     "inspectionNotes" TEXT,
ADD COLUMN     "rejectedQty" INTEGER NOT NULL DEFAULT 0;

-- AlterTable
ALTER TABLE "quotation" ADD COLUMN     "deletedAt" TIMESTAMP(3);

-- AlterTable
ALTER TABLE "quotation_bid" ADD COLUMN     "currency" TEXT NOT NULL DEFAULT 'TZS',
ADD COLUMN     "paymentTerms" TEXT,
ADD COLUMN     "qualityRating" INTEGER,
ADD COLUMN     "rejectionReason" TEXT,
ADD COLUMN     "status" TEXT NOT NULL DEFAULT 'pending',
ADD COLUMN     "warrantyDays" INTEGER;

-- AlterTable
ALTER TABLE "shipment" ADD COLUMN     "deliveryMode" "delivery_mode",
ADD COLUMN     "deliveryProviderId" INTEGER,
ADD COLUMN     "deliveryProviderType" TEXT,
ADD COLUMN     "dispatchDate" TIMESTAMP(3),
ADD COLUMN     "handoverReference" TEXT,
ADD COLUMN     "notes" TEXT,
ADD COLUMN     "trackingNumber" TEXT;

-- AlterTable
ALTER TABLE "store" ADD COLUMN     "deletedAt" TIMESTAMP(3);

-- AlterTable
ALTER TABLE "storeInventory" ADD COLUMN     "compareAtPrice" DOUBLE PRECISION,
ADD COLUMN     "deletedAt" TIMESTAMP(3),
ADD COLUMN     "discountPercent" DOUBLE PRECISION,
ADD COLUMN     "isFeatured" BOOLEAN NOT NULL DEFAULT false,
ADD COLUMN     "isTopSeller" BOOLEAN NOT NULL DEFAULT false,
ADD COLUMN     "isWholesaleEligible" BOOLEAN NOT NULL DEFAULT false,
ADD COLUMN     "minOrderQty" INTEGER NOT NULL DEFAULT 1,
ADD COLUMN     "minimumWholesaleQty" INTEGER,
ADD COLUMN     "reservedQty" DOUBLE PRECISION NOT NULL DEFAULT 0,
ADD COLUMN     "wholesalePrice" DOUBLE PRECISION;

-- AlterTable
ALTER TABLE "supplier" ADD COLUMN     "contactPerson" TEXT,
ADD COLUMN     "deletedAt" TIMESTAMP(3),
ADD COLUMN     "description" TEXT,
ADD COLUMN     "website" TEXT;

-- AlterTable
ALTER TABLE "supplier_product" ADD COLUMN     "compareAtPrice" DECIMAL(12,2),
ADD COLUMN     "deletedAt" TIMESTAMP(3),
ADD COLUMN     "discountPercent" DOUBLE PRECISION,
ADD COLUMN     "isFeatured" BOOLEAN NOT NULL DEFAULT false,
ADD COLUMN     "isTopSeller" BOOLEAN NOT NULL DEFAULT false,
ADD COLUMN     "isWholesaleEligible" BOOLEAN NOT NULL DEFAULT false,
ADD COLUMN     "minimumWholesaleQty" INTEGER,
ADD COLUMN     "wholesalePrice" DECIMAL(12,2);

-- AlterTable
ALTER TABLE "unitgroups" ADD COLUMN     "deletedAt" TIMESTAMP(3);

-- CreateTable
CREATE TABLE "transport_rule" (
    "id" SERIAL NOT NULL,
    "name" TEXT NOT NULL,
    "zone" TEXT NOT NULL,
    "baseRate" DECIMAL(12,2) NOT NULL,
    "ratePercent" DECIMAL(10,4),
    "minQty" INTEGER NOT NULL DEFAULT 1,
    "maxQty" INTEGER,
    "minWeight" DOUBLE PRECISION,
    "maxWeight" DOUBLE PRECISION,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "priority" INTEGER NOT NULL DEFAULT 0,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "deletedAt" TIMESTAMP(3),

    CONSTRAINT "transport_rule_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "delivery_cutoff_rule" (
    "id" SERIAL NOT NULL,
    "name" TEXT NOT NULL,
    "cutoffTime" TEXT NOT NULL,
    "beforeCutoffOffsetDays" INTEGER NOT NULL DEFAULT 1,
    "afterCutoffOffsetDays" INTEGER NOT NULL DEFAULT 2,
    "appliesToSources" TEXT[],
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "deletedAt" TIMESTAMP(3),

    CONSTRAINT "delivery_cutoff_rule_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "cart" (
    "cartId" SERIAL NOT NULL,
    "customerId" INTEGER,
    "sessionKey" TEXT,
    "currency" TEXT NOT NULL DEFAULT 'TZS',
    "expiresAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "cart_pkey" PRIMARY KEY ("cartId")
);

-- CreateTable
CREATE TABLE "cart_item" (
    "cartItemId" SERIAL NOT NULL,
    "cartId" INTEGER NOT NULL,
    "inventoryId" INTEGER,
    "productName" TEXT NOT NULL,
    "quantity" INTEGER NOT NULL DEFAULT 1,
    "unitPrice" DECIMAL(12,2) NOT NULL,
    "notes" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "cart_item_pkey" PRIMARY KEY ("cartItemId")
);

-- CreateTable
CREATE TABLE "order_request" (
    "requestId" SERIAL NOT NULL,
    "requestNumber" TEXT NOT NULL,
    "customerId" INTEGER,
    "status" "order_request_status" NOT NULL DEFAULT 'initiated',
    "source" "order_source" NOT NULL DEFAULT 'website',
    "currency" TEXT NOT NULL DEFAULT 'TZS',
    "notes" TEXT,
    "quotationId" INTEGER,
    "proformaId" INTEGER,
    "orderId" INTEGER,
    "subTotal" DECIMAL(12,2),
    "shippingFee" DECIMAL(12,2) DEFAULT 0,
    "taxAmount" DECIMAL(12,2) DEFAULT 0,
    "discountAmount" DECIMAL(12,2) DEFAULT 0,
    "deliveryCost" DECIMAL(12,2) DEFAULT 0,
    "totalAmount" DECIMAL(12,2),
    "fulfillmentMode" "fulfill_type",
    "deliveryMode" "delivery_mode",
    "customerApprovedAt" TIMESTAMP(3),
    "pricingLockedAt" TIMESTAMP(3),
    "cancellationReason" TEXT,
    "cancelledAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "order_request_pkey" PRIMARY KEY ("requestId")
);

-- CreateTable
CREATE TABLE "order_request_item" (
    "itemId" SERIAL NOT NULL,
    "requestId" INTEGER NOT NULL,
    "inventoryId" INTEGER,
    "productName" TEXT NOT NULL,
    "quantity" INTEGER NOT NULL,
    "unitPrice" DECIMAL(12,2) NOT NULL,
    "lineTotal" DECIMAL(12,2) NOT NULL,
    "notes" TEXT,

    CONSTRAINT "order_request_item_pkey" PRIMARY KEY ("itemId")
);

-- CreateTable
CREATE TABLE "order_request_step" (
    "stepId" SERIAL NOT NULL,
    "requestId" INTEGER NOT NULL,
    "fromStatus" "order_request_status",
    "toStatus" "order_request_status" NOT NULL,
    "actorId" INTEGER,
    "actorType" TEXT DEFAULT 'system',
    "notes" TEXT,
    "metadata" JSONB,
    "triggeredAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "order_request_step_pkey" PRIMARY KEY ("stepId")
);

-- CreateTable
CREATE TABLE "order_proforma" (
    "proformaId" SERIAL NOT NULL,
    "proformaNumber" TEXT NOT NULL,
    "customerId" INTEGER,
    "status" "proforma_status" NOT NULL DEFAULT 'draft',
    "subTotal" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "deliveryCost" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "totalAmount" DECIMAL(12,2) NOT NULL,
    "baseCost" DECIMAL(12,2),
    "profitAmount" DECIMAL(12,2),
    "platformFeeAmount" DECIMAL(12,2),
    "transportMarginAmount" DECIMAL(12,2),
    "itemSubTotal" DECIMAL(12,2),
    "shippingFee" DECIMAL(12,2),
    "taxAmount" DECIMAL(12,2) DEFAULT 0,
    "discountAmount" DECIMAL(12,2) DEFAULT 0,
    "fulfillmentMode" "fulfill_type",
    "deliveryMode" "delivery_mode",
    "deliveryCostSource" TEXT,
    "pricingConfigId" INTEGER,
    "pricingSnapshot" JSONB,
    "pricingLockedAt" TIMESTAMP(3),
    "validUntil" TIMESTAMP(3),
    "notes" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "order_proforma_pkey" PRIMARY KEY ("proformaId")
);

-- CreateTable
CREATE TABLE "order_proforma_item" (
    "itemId" SERIAL NOT NULL,
    "proformaId" INTEGER NOT NULL,
    "inventoryId" INTEGER,
    "productName" TEXT NOT NULL,
    "quantity" INTEGER NOT NULL,
    "unitPrice" DECIMAL(12,2) NOT NULL,
    "lineTotal" DECIMAL(12,2) NOT NULL,
    "costPrice" DECIMAL(12,2),
    "baseCost" DECIMAL(12,2),
    "profitAmount" DECIMAL(12,2),
    "platformFeeAmount" DECIMAL(12,2),
    "transportMarginAmount" DECIMAL(12,2),
    "fulfillmentMode" "fulfill_type",
    "deliveryMode" "delivery_mode",

    CONSTRAINT "order_proforma_item_pkey" PRIMARY KEY ("itemId")
);

-- CreateTable
CREATE TABLE "quotation_bid_item" (
    "bidItemId" SERIAL NOT NULL,
    "bidId" INTEGER NOT NULL,
    "productName" TEXT NOT NULL,
    "inventoryId" INTEGER,
    "unitPrice" DECIMAL(12,2) NOT NULL,
    "quantity" INTEGER NOT NULL,
    "lineTotal" DECIMAL(12,2) NOT NULL,
    "notes" TEXT,

    CONSTRAINT "quotation_bid_item_pkey" PRIMARY KEY ("bidItemId")
);

-- CreateTable
CREATE TABLE "rfq_recipient" (
    "recipientId" SERIAL NOT NULL,
    "quotationId" INTEGER NOT NULL,
    "supplierId" INTEGER NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'invited',
    "invitedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "respondedAt" TIMESTAMP(3),
    "declinedAt" TIMESTAMP(3),
    "notes" TEXT,

    CONSTRAINT "rfq_recipient_pkey" PRIMARY KEY ("recipientId")
);

-- CreateTable
CREATE TABLE "invoice_item" (
    "itemId" SERIAL NOT NULL,
    "invoiceId" INTEGER NOT NULL,
    "purchaseOrderItemId" INTEGER,
    "inventoryId" INTEGER,
    "description" TEXT NOT NULL,
    "qty" INTEGER NOT NULL,
    "unitPrice" DECIMAL(12,2) NOT NULL,
    "lineTotal" DECIMAL(12,2) NOT NULL,

    CONSTRAINT "invoice_item_pkey" PRIMARY KEY ("itemId")
);

-- CreateTable
CREATE TABLE "payment_record" (
    "id" SERIAL NOT NULL,
    "orderId" INTEGER,
    "provider" "payment_provider" NOT NULL,
    "method" "payment_method" NOT NULL,
    "channel" TEXT,
    "amount" DECIMAL(12,2) NOT NULL,
    "currency" TEXT NOT NULL DEFAULT 'TZS',
    "status" "payment_status2" NOT NULL DEFAULT 'pending',
    "providerReference" TEXT,
    "merchantReference" TEXT NOT NULL,
    "phoneNumber" TEXT,
    "email" TEXT,
    "rawPayload" JSONB,
    "failureReason" TEXT,
    "retryCount" INTEGER NOT NULL DEFAULT 0,
    "expiresAt" TIMESTAMP(3),
    "paidAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "payment_record_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "payment_attempt" (
    "id" SERIAL NOT NULL,
    "paymentId" INTEGER NOT NULL,
    "attemptNumber" INTEGER NOT NULL,
    "provider" TEXT NOT NULL,
    "requestPayload" JSONB,
    "responsePayload" JSONB,
    "status" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "payment_attempt_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "webhook_event" (
    "id" SERIAL NOT NULL,
    "provider" TEXT NOT NULL,
    "eventType" TEXT NOT NULL,
    "payload" JSONB NOT NULL,
    "signatureValid" BOOLEAN NOT NULL DEFAULT false,
    "processed" BOOLEAN NOT NULL DEFAULT false,
    "processedAt" TIMESTAMP(3),
    "error" TEXT,
    "idempotencyKey" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "webhook_event_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "reconciliation_log" (
    "id" SERIAL NOT NULL,
    "paymentId" INTEGER NOT NULL,
    "providerStatus" TEXT NOT NULL,
    "internalStatus" TEXT NOT NULL,
    "actionTaken" TEXT NOT NULL,
    "notes" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "reconciliation_log_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "refund_record" (
    "id" SERIAL NOT NULL,
    "paymentId" INTEGER NOT NULL,
    "amount" DECIMAL(12,2) NOT NULL,
    "providerReference" TEXT,
    "status" TEXT NOT NULL DEFAULT 'pending',
    "reason" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "refund_record_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fallback_payment" (
    "id" SERIAL NOT NULL,
    "orderId" INTEGER NOT NULL,
    "originalPaymentId" INTEGER,
    "method" "fallback_payment_method" NOT NULL,
    "reference" TEXT,
    "amount" DECIMAL(12,2) NOT NULL,
    "currency" TEXT NOT NULL DEFAULT 'TZS',
    "proofUrl" TEXT,
    "notes" TEXT,
    "paymentInstructions" JSONB,
    "status" "fallback_payment_status" NOT NULL DEFAULT 'submitted',
    "submittedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "submittedByCustomerId" INTEGER,
    "confirmedById" INTEGER,
    "confirmedAt" TIMESTAMP(3),
    "confirmationNotes" TEXT,
    "rejectedById" INTEGER,
    "rejectedAt" TIMESTAMP(3),
    "rejectionReason" TEXT,
    "notificationSent" BOOLEAN NOT NULL DEFAULT false,
    "notifiedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fallback_payment_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "audit_log" (
    "id" SERIAL NOT NULL,
    "actorUserId" INTEGER,
    "action" TEXT NOT NULL,
    "targetType" TEXT,
    "targetId" TEXT,
    "beforeState" JSONB,
    "afterState" JSONB,
    "notes" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "audit_log_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "website_section" (
    "id" SERIAL NOT NULL,
    "sectionKey" TEXT NOT NULL,
    "heading" TEXT,
    "subheading" TEXT,
    "body" TEXT,
    "imageUrl" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "website_section_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "website_item" (
    "id" SERIAL NOT NULL,
    "sectionId" INTEGER NOT NULL,
    "itemKey" TEXT NOT NULL,
    "title" TEXT,
    "description" TEXT,
    "imageUrl" TEXT,
    "extra" JSONB,
    "sortOrder" INTEGER NOT NULL DEFAULT 0,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "deletedAt" TIMESTAMP(3),

    CONSTRAINT "website_item_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "contact_message" (
    "id" SERIAL NOT NULL,
    "name" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "subject" TEXT,
    "message" TEXT NOT NULL,
    "isRead" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "contact_message_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "product_review" (
    "reviewId" SERIAL NOT NULL,
    "inventoryId" INTEGER,
    "customerId" INTEGER,
    "reviewerName" TEXT NOT NULL,
    "rating" INTEGER NOT NULL,
    "comment" TEXT,
    "isVerifiedPurchase" BOOLEAN NOT NULL DEFAULT false,
    "isApproved" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "product_review_pkey" PRIMARY KEY ("reviewId")
);

-- CreateTable
CREATE TABLE "procurement_request" (
    "procurementId" SERIAL NOT NULL,
    "procurementNumber" TEXT NOT NULL,
    "status" "procurement_status" NOT NULL DEFAULT 'draft',
    "type" "procurement_type" NOT NULL DEFAULT 'standard',
    "priority" "priority_level" NOT NULL DEFAULT 'medium',
    "requestedById" INTEGER,
    "description" TEXT,
    "internalNotes" TEXT,
    "quotationId" INTEGER,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "deletedAt" TIMESTAMP(3),

    CONSTRAINT "procurement_request_pkey" PRIMARY KEY ("procurementId")
);

-- CreateTable
CREATE TABLE "procurement_request_item" (
    "itemId" SERIAL NOT NULL,
    "procurementId" INTEGER NOT NULL,
    "inventoryId" INTEGER,
    "productName" TEXT NOT NULL,
    "requestedQty" INTEGER NOT NULL,
    "approvedQty" INTEGER,
    "unitId" INTEGER,
    "targetBuyPrice" DECIMAL(12,2),
    "justification" TEXT,

    CONSTRAINT "procurement_request_item_pkey" PRIMARY KEY ("itemId")
);

-- CreateTable
CREATE TABLE "procurement_step" (
    "stepId" SERIAL NOT NULL,
    "procurementId" INTEGER NOT NULL,
    "fromStatus" "procurement_status" NOT NULL,
    "toStatus" "procurement_status" NOT NULL,
    "actorId" INTEGER,
    "actorType" TEXT DEFAULT 'admin',
    "notes" TEXT,
    "metadata" JSONB,
    "triggeredAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "procurement_step_pkey" PRIMARY KEY ("stepId")
);

-- CreateTable
CREATE TABLE "order_step" (
    "stepId" SERIAL NOT NULL,
    "orderId" INTEGER NOT NULL,
    "fromStatus" "order_status" NOT NULL,
    "toStatus" "order_status" NOT NULL,
    "actorId" INTEGER,
    "actorType" TEXT DEFAULT 'admin',
    "notes" TEXT,
    "metadata" JSONB,
    "triggeredAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "order_step_pkey" PRIMARY KEY ("stepId")
);

-- CreateTable
CREATE TABLE "stock_transaction" (
    "txId" SERIAL NOT NULL,
    "txType" "stock_tx_type" NOT NULL,
    "inventoryId" INTEGER NOT NULL,
    "batchId" INTEGER,
    "procurementId" INTEGER,
    "orderId" INTEGER,
    "orderItemId" INTEGER,
    "disposalId" INTEGER,
    "adjustmentId" INTEGER,
    "qtyBefore" DOUBLE PRECISION NOT NULL,
    "qtyAfter" DOUBLE PRECISION NOT NULL,
    "delta" DOUBLE PRECISION NOT NULL,
    "actorId" INTEGER,
    "actorType" TEXT DEFAULT 'system',
    "reason" TEXT,
    "notes" TEXT,
    "reference" TEXT,
    "verifiedById" INTEGER,
    "verifiedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "stock_transaction_pkey" PRIMARY KEY ("txId")
);

-- CreateTable
CREATE TABLE "disposal_request" (
    "disposalId" SERIAL NOT NULL,
    "disposalNumber" TEXT NOT NULL,
    "requestedById" INTEGER,
    "status" "disposal_status" NOT NULL DEFAULT 'draft',
    "reason" "disposal_reason" NOT NULL,
    "description" TEXT,
    "approvedById" INTEGER,
    "approvedAt" TIMESTAMP(3),
    "executedById" INTEGER,
    "executedAt" TIMESTAMP(3),
    "reportUrl" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "disposal_request_pkey" PRIMARY KEY ("disposalId")
);

-- CreateTable
CREATE TABLE "disposal_item" (
    "disposalItemId" SERIAL NOT NULL,
    "disposalId" INTEGER NOT NULL,
    "inventoryId" INTEGER NOT NULL,
    "batchId" INTEGER,
    "qtyToDispose" DOUBLE PRECISION NOT NULL,
    "qtyDisposed" DOUBLE PRECISION NOT NULL DEFAULT 0,
    "costAtDisposal" DECIMAL(12,2),

    CONSTRAINT "disposal_item_pkey" PRIMARY KEY ("disposalItemId")
);

-- CreateTable
CREATE TABLE "adjustment_request" (
    "adjustmentId" SERIAL NOT NULL,
    "adjustmentNumber" TEXT NOT NULL,
    "requestedById" INTEGER,
    "status" "adjustment_status" NOT NULL DEFAULT 'draft',
    "type" "adjustment_type" NOT NULL,
    "reason" TEXT NOT NULL,
    "description" TEXT,
    "approvedById" INTEGER,
    "approvedAt" TIMESTAMP(3),
    "appliedById" INTEGER,
    "appliedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "adjustment_request_pkey" PRIMARY KEY ("adjustmentId")
);

-- CreateTable
CREATE TABLE "adjustment_item" (
    "adjustmentItemId" SERIAL NOT NULL,
    "adjustmentId" INTEGER NOT NULL,
    "inventoryId" INTEGER NOT NULL,
    "batchId" INTEGER,
    "currentQty" DOUBLE PRECISION NOT NULL,
    "targetQty" DOUBLE PRECISION NOT NULL,
    "delta" DOUBLE PRECISION NOT NULL,
    "reason" TEXT,

    CONSTRAINT "adjustment_item_pkey" PRIMARY KEY ("adjustmentItemId")
);

-- CreateTable
CREATE TABLE "deletion_request" (
    "deletionId" SERIAL NOT NULL,
    "deletionNumber" TEXT NOT NULL,
    "requestedById" INTEGER,
    "status" "deletion_status" NOT NULL DEFAULT 'pending',
    "entityType" TEXT NOT NULL,
    "entityId" INTEGER NOT NULL,
    "reason" TEXT NOT NULL,
    "description" TEXT,
    "safetyCheck" JSONB,
    "approvedById" INTEGER,
    "approvedAt" TIMESTAMP(3),
    "executedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "deletion_request_pkey" PRIMARY KEY ("deletionId")
);

-- CreateTable
CREATE TABLE "workflow_approval" (
    "approvalId" SERIAL NOT NULL,
    "entityType" "approval_entity" NOT NULL,
    "procurementId" INTEGER,
    "disposalId" INTEGER,
    "adjustmentId" INTEGER,
    "deletionId" INTEGER,
    "orderId" INTEGER,
    "requestedById" INTEGER,
    "requestedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "approvedById" INTEGER,
    "status" "approval_status" NOT NULL DEFAULT 'pending',
    "decidedAt" TIMESTAMP(3),
    "reason" TEXT,
    "notes" TEXT,
    "escalatedToId" INTEGER,
    "escalatedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "workflow_approval_pkey" PRIMARY KEY ("approvalId")
);

-- CreateTable
CREATE TABLE "order_fulfillment" (
    "fulfillmentId" SERIAL NOT NULL,
    "orderId" INTEGER NOT NULL,
    "type" "fulfill_type" NOT NULL DEFAULT 'stocked',
    "status" "fulfillment_status" NOT NULL DEFAULT 'pending',
    "supplierId" INTEGER,
    "supplierName" TEXT,
    "supplierReference" TEXT,
    "supplierConfirmationRef" TEXT,
    "expectedShipDate" TIMESTAMP(3),
    "assignedToId" INTEGER,
    "trackingNumber" TEXT,
    "courierName" TEXT,
    "startedAt" TIMESTAMP(3),
    "dispatchedAt" TIMESTAMP(3),
    "completedAt" TIMESTAMP(3),
    "deliveredAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "order_fulfillment_pkey" PRIMARY KEY ("fulfillmentId")
);

-- CreateTable
CREATE TABLE "fulfillment_item" (
    "itemId" SERIAL NOT NULL,
    "fulfillmentId" INTEGER NOT NULL,
    "orderItemId" INTEGER NOT NULL,
    "inventoryId" INTEGER,
    "batchId" INTEGER,
    "qtyRequired" INTEGER NOT NULL,
    "qtyPicked" INTEGER NOT NULL DEFAULT 0,
    "qtyPacked" INTEGER NOT NULL DEFAULT 0,
    "qtyShipped" INTEGER NOT NULL DEFAULT 0,
    "qtyDelivered" INTEGER NOT NULL DEFAULT 0,
    "status" TEXT NOT NULL DEFAULT 'pending',
    "supplierProductId" TEXT,
    "supplierReference" TEXT,

    CONSTRAINT "fulfillment_item_pkey" PRIMARY KEY ("itemId")
);

-- CreateTable
CREATE TABLE "fulfillment_step" (
    "stepId" SERIAL NOT NULL,
    "fulfillmentId" INTEGER NOT NULL,
    "stage" "fulfillment_stage" NOT NULL,
    "actorId" INTEGER,
    "actorType" TEXT DEFAULT 'admin',
    "notes" TEXT,
    "metadata" JSONB,
    "timestamp" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "fulfillment_step_pkey" PRIMARY KEY ("stepId")
);

-- CreateTable
CREATE TABLE "workflow_event" (
    "eventId" SERIAL NOT NULL,
    "module" TEXT NOT NULL,
    "action" TEXT NOT NULL,
    "entityType" TEXT NOT NULL,
    "entityId" INTEGER NOT NULL,
    "actorId" INTEGER,
    "actorType" TEXT,
    "actorIp" TEXT,
    "fromState" TEXT,
    "toState" TEXT,
    "before" JSONB,
    "after" JSONB,
    "description" TEXT,
    "metadata" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "workflow_event_pkey" PRIMARY KEY ("eventId")
);

-- CreateTable
CREATE TABLE "wf_instance" (
    "instanceId" SERIAL NOT NULL,
    "entityType" TEXT NOT NULL,
    "entityId" INTEGER NOT NULL,
    "workflowName" TEXT NOT NULL,
    "currentStatus" TEXT NOT NULL,
    "initiatedById" INTEGER,
    "completedAt" TIMESTAMP(3),
    "cancelledAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "wf_instance_pkey" PRIMARY KEY ("instanceId")
);

-- CreateTable
CREATE TABLE "wf_step" (
    "stepId" SERIAL NOT NULL,
    "instanceId" INTEGER NOT NULL,
    "fromStatus" TEXT,
    "toStatus" TEXT NOT NULL,
    "actorId" INTEGER,
    "actorType" TEXT NOT NULL DEFAULT 'admin',
    "remarks" TEXT,
    "metadata" JSONB,
    "triggeredAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "wf_step_pkey" PRIMARY KEY ("stepId")
);

-- CreateTable
CREATE TABLE "wf_approval" (
    "approvalId" SERIAL NOT NULL,
    "instanceId" INTEGER NOT NULL,
    "fromStatus" TEXT NOT NULL,
    "toStatus" TEXT NOT NULL,
    "requestedById" INTEGER,
    "requestedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "decidedById" INTEGER,
    "status" "wf_approval_status" NOT NULL DEFAULT 'pending',
    "decidedAt" TIMESTAMP(3),
    "remarks" TEXT,

    CONSTRAINT "wf_approval_pkey" PRIMARY KEY ("approvalId")
);

-- CreateTable
CREATE TABLE "product_request" (
    "requestId" SERIAL NOT NULL,
    "status" "product_request_status" NOT NULL DEFAULT 'draft',
    "productName" TEXT NOT NULL,
    "sku" TEXT NOT NULL,
    "description" TEXT,
    "notes" TEXT,
    "buyingPrice" DOUBLE PRECISION,
    "sellingPrice" DOUBLE PRECISION,
    "quantity" DOUBLE PRECISION,
    "minOrderQty" INTEGER,
    "image" TEXT,
    "categoryId" INTEGER,
    "supplierId" INTEGER,
    "unitId" INTEGER,
    "inventoryId" INTEGER,
    "requestedById" INTEGER,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "product_request_pkey" PRIMARY KEY ("requestId")
);

-- CreateTable
CREATE TABLE "inventory_request" (
    "requestId" SERIAL NOT NULL,
    "requestNumber" TEXT NOT NULL,
    "type" "inventory_request_type" NOT NULL,
    "status" "inventory_request_status" NOT NULL DEFAULT 'draft',
    "productName" TEXT NOT NULL,
    "sku" TEXT,
    "description" TEXT,
    "notes" TEXT,
    "categoryId" INTEGER,
    "supplierId" INTEGER,
    "unitId" INTEGER,
    "estimatedCost" DOUBLE PRECISION,
    "sellingPrice" DOUBLE PRECISION,
    "inventoryId" INTEGER,
    "batchNumber" TEXT,
    "quantity" DOUBLE PRECISION NOT NULL,
    "procurementId" INTEGER,
    "adjustmentId" INTEGER,
    "requestedById" INTEGER,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "inventory_request_pkey" PRIMARY KEY ("requestId")
);

-- CreateTable
CREATE TABLE "inventory_edit_request" (
    "editRequestId" SERIAL NOT NULL,
    "editRequestNumber" TEXT NOT NULL,
    "inventoryId" INTEGER NOT NULL,
    "requestType" "inventory_edit_type" NOT NULL,
    "status" "inventory_edit_status" NOT NULL DEFAULT 'pending',
    "payload" JSONB NOT NULL,
    "snapshotBefore" JSONB,
    "reason" TEXT,
    "notes" TEXT,
    "adjustmentId" INTEGER,
    "procurementId" INTEGER,
    "requestedById" INTEGER,
    "appliedById" INTEGER,
    "appliedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "inventory_edit_request_pkey" PRIMARY KEY ("editRequestId")
);

-- CreateTable
CREATE TABLE "pricing_config" (
    "id" SERIAL NOT NULL,
    "name" TEXT NOT NULL,
    "description" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "isDefault" BOOLEAN NOT NULL DEFAULT false,
    "priority" INTEGER NOT NULL DEFAULT 0,
    "currency" TEXT NOT NULL DEFAULT 'TZS',
    "profitMarginPercent" DECIMAL(8,4) NOT NULL DEFAULT 2.0,
    "platformFeePercent" DECIMAL(8,4) NOT NULL DEFAULT 1.1,
    "transportMarginPercent" DECIMAL(8,4) NOT NULL DEFAULT 1.0,
    "supplierDeliveryEnabled" BOOLEAN NOT NULL DEFAULT true,
    "kemetDeliveryEnabled" BOOLEAN NOT NULL DEFAULT true,
    "thirdPartyDeliveryEnabled" BOOLEAN NOT NULL DEFAULT true,
    "pickupEnabled" BOOLEAN NOT NULL DEFAULT false,
    "baseDeliveryFee" DECIMAL(12,2),
    "flatDeliveryFee" DECIMAL(12,2),
    "perKmRate" DECIMAL(10,4),
    "perKgRate" DECIMAL(10,4),
    "appliesTo" TEXT,
    "customerType" TEXT,
    "region" TEXT,
    "zone" TEXT,
    "distanceRules" JSONB,
    "deletedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "pricing_config_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "shipment_step" (
    "stepId" SERIAL NOT NULL,
    "shipmentId" INTEGER NOT NULL,
    "stage" TEXT NOT NULL,
    "location" TEXT,
    "notes" TEXT,
    "actorId" INTEGER,
    "actorType" TEXT DEFAULT 'system',
    "timestamp" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "shipment_step_pkey" PRIMARY KEY ("stepId")
);

-- CreateTable
CREATE TABLE "delivery_config" (
    "id" SERIAL NOT NULL,
    "name" TEXT NOT NULL,
    "description" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "isDefault" BOOLEAN NOT NULL DEFAULT false,
    "allowedModes" TEXT[],
    "defaultMode" "delivery_mode" NOT NULL DEFAULT 'kemet_delivery',
    "cutoffTime" TEXT,
    "operatingDays" TEXT[],
    "maxDailyDeliveries" INTEGER,
    "deliveryLeadTimeDays" INTEGER NOT NULL DEFAULT 1,
    "standardDeliveryDays" INTEGER NOT NULL DEFAULT 3,
    "expressDeliveryDays" INTEGER NOT NULL DEFAULT 1,
    "expressAvailable" BOOLEAN NOT NULL DEFAULT false,
    "expressSurcharge" DECIMAL(12,2),
    "region" TEXT,
    "zone" TEXT,
    "deletedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "delivery_config_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "transport_config" (
    "id" SERIAL NOT NULL,
    "name" TEXT NOT NULL,
    "description" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "isDefault" BOOLEAN NOT NULL DEFAULT false,
    "baseRate" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "perKmRate" DECIMAL(10,4) NOT NULL DEFAULT 0,
    "perKgRate" DECIMAL(10,4) NOT NULL DEFAULT 0,
    "minimumCharge" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "distanceBands" JSONB,
    "weightBands" JSONB,
    "appliesTo" TEXT,
    "region" TEXT,
    "deletedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "transport_config_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "workflow_config" (
    "id" SERIAL NOT NULL,
    "domain" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "description" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "autoAdvanceOnPayment" BOOLEAN NOT NULL DEFAULT true,
    "requiresDeliveryAssignment" BOOLEAN NOT NULL DEFAULT false,
    "allowSelfApproval" BOOLEAN NOT NULL DEFAULT false,
    "notifyOnAdvance" BOOLEAN NOT NULL DEFAULT true,
    "notifyChannels" TEXT[],
    "stateSlaHours" JSONB,
    "extraConfig" JSONB,
    "deletedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "workflow_config_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "system_config" (
    "id" SERIAL NOT NULL,
    "key" TEXT NOT NULL,
    "value" JSONB NOT NULL,
    "label" TEXT,
    "description" TEXT,
    "group" TEXT,
    "isPublic" BOOLEAN NOT NULL DEFAULT false,
    "isReadOnly" BOOLEAN NOT NULL DEFAULT false,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "updatedById" INTEGER,

    CONSTRAINT "system_config_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ecommerce_pricing_rule" (
    "id" SERIAL NOT NULL,
    "name" TEXT NOT NULL,
    "code" TEXT NOT NULL,
    "description" TEXT,
    "targetProfitType" TEXT NOT NULL DEFAULT 'percent_of_buying',
    "targetProfitRate" DECIMAL(8,4) NOT NULL DEFAULT 2.0,
    "platformFeeType" TEXT NOT NULL DEFAULT 'percent_of_selling',
    "platformFeeRate" DECIMAL(8,4) NOT NULL DEFAULT 1.1,
    "includePlatformFeeInPrice" BOOLEAN NOT NULL DEFAULT true,
    "roundingEnabled" BOOLEAN NOT NULL DEFAULT true,
    "roundingRuleId" INTEGER,
    "currency" TEXT NOT NULL DEFAULT 'TZS',
    "isDefault" BOOLEAN NOT NULL DEFAULT false,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "effectiveFrom" TIMESTAMP(3),
    "effectiveTo" TIMESTAMP(3),
    "deletedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "ecommerce_pricing_rule_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "rounding_rule" (
    "id" SERIAL NOT NULL,
    "name" TEXT NOT NULL,
    "code" TEXT NOT NULL,
    "description" TEXT,
    "roundingType" TEXT NOT NULL DEFAULT 'banded',
    "roundingDirection" TEXT NOT NULL DEFAULT 'UP',
    "stepSize" INTEGER NOT NULL DEFAULT 500,
    "isDefault" BOOLEAN NOT NULL DEFAULT false,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "deletedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "rounding_rule_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ecommerce_delivery_rule" (
    "id" SERIAL NOT NULL,
    "name" TEXT NOT NULL,
    "code" TEXT NOT NULL,
    "description" TEXT,
    "region" TEXT,
    "city" TEXT,
    "zone" TEXT,
    "appliesToCustomerType" TEXT,
    "appliesToFulfillmentType" TEXT,
    "appliesToProductType" TEXT,
    "ruleType" TEXT NOT NULL DEFAULT 'percentage',
    "ratePercent" DECIMAL(8,4),
    "fixedAmount" DECIMAL(12,2),
    "minOrderValue" DECIMAL(12,2),
    "maxOrderValue" DECIMAL(12,2),
    "shippingIncludedInSellingPrice" BOOLEAN NOT NULL DEFAULT false,
    "priority" INTEGER NOT NULL DEFAULT 0,
    "isDefault" BOOLEAN NOT NULL DEFAULT false,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "deletedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "ecommerce_delivery_rule_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "cart_customerId_key" ON "cart"("customerId");

-- CreateIndex
CREATE UNIQUE INDEX "cart_sessionKey_key" ON "cart"("sessionKey");

-- CreateIndex
CREATE UNIQUE INDEX "order_request_requestNumber_key" ON "order_request"("requestNumber");

-- CreateIndex
CREATE UNIQUE INDEX "order_request_quotationId_key" ON "order_request"("quotationId");

-- CreateIndex
CREATE UNIQUE INDEX "order_request_proformaId_key" ON "order_request"("proformaId");

-- CreateIndex
CREATE UNIQUE INDEX "order_request_orderId_key" ON "order_request"("orderId");

-- CreateIndex
CREATE UNIQUE INDEX "order_proforma_proformaNumber_key" ON "order_proforma"("proformaNumber");

-- CreateIndex
CREATE UNIQUE INDEX "rfq_recipient_quotationId_supplierId_key" ON "rfq_recipient"("quotationId", "supplierId");

-- CreateIndex
CREATE UNIQUE INDEX "payment_record_providerReference_key" ON "payment_record"("providerReference");

-- CreateIndex
CREATE UNIQUE INDEX "payment_record_merchantReference_key" ON "payment_record"("merchantReference");

-- CreateIndex
CREATE INDEX "payment_record_status_idx" ON "payment_record"("status");

-- CreateIndex
CREATE INDEX "payment_record_orderId_idx" ON "payment_record"("orderId");

-- CreateIndex
CREATE INDEX "payment_record_createdAt_idx" ON "payment_record"("createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "webhook_event_idempotencyKey_key" ON "webhook_event"("idempotencyKey");

-- CreateIndex
CREATE INDEX "webhook_event_provider_processed_idx" ON "webhook_event"("provider", "processed");

-- CreateIndex
CREATE INDEX "webhook_event_createdAt_idx" ON "webhook_event"("createdAt");

-- CreateIndex
CREATE INDEX "fallback_payment_orderId_idx" ON "fallback_payment"("orderId");

-- CreateIndex
CREATE INDEX "fallback_payment_status_idx" ON "fallback_payment"("status");

-- CreateIndex
CREATE INDEX "fallback_payment_createdAt_idx" ON "fallback_payment"("createdAt");

-- CreateIndex
CREATE INDEX "audit_log_targetType_targetId_idx" ON "audit_log"("targetType", "targetId");

-- CreateIndex
CREATE INDEX "audit_log_createdAt_idx" ON "audit_log"("createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "website_section_sectionKey_key" ON "website_section"("sectionKey");

-- CreateIndex
CREATE UNIQUE INDEX "website_item_sectionId_itemKey_key" ON "website_item"("sectionId", "itemKey");

-- CreateIndex
CREATE INDEX "product_review_inventoryId_idx" ON "product_review"("inventoryId");

-- CreateIndex
CREATE INDEX "product_review_customerId_idx" ON "product_review"("customerId");

-- CreateIndex
CREATE UNIQUE INDEX "procurement_request_procurementNumber_key" ON "procurement_request"("procurementNumber");

-- CreateIndex
CREATE UNIQUE INDEX "procurement_request_quotationId_key" ON "procurement_request"("quotationId");

-- CreateIndex
CREATE INDEX "stock_transaction_inventoryId_idx" ON "stock_transaction"("inventoryId");

-- CreateIndex
CREATE INDEX "stock_transaction_txType_idx" ON "stock_transaction"("txType");

-- CreateIndex
CREATE INDEX "stock_transaction_orderId_idx" ON "stock_transaction"("orderId");

-- CreateIndex
CREATE INDEX "stock_transaction_procurementId_idx" ON "stock_transaction"("procurementId");

-- CreateIndex
CREATE UNIQUE INDEX "disposal_request_disposalNumber_key" ON "disposal_request"("disposalNumber");

-- CreateIndex
CREATE UNIQUE INDEX "adjustment_request_adjustmentNumber_key" ON "adjustment_request"("adjustmentNumber");

-- CreateIndex
CREATE UNIQUE INDEX "deletion_request_deletionNumber_key" ON "deletion_request"("deletionNumber");

-- CreateIndex
CREATE UNIQUE INDEX "order_fulfillment_orderId_key" ON "order_fulfillment"("orderId");

-- CreateIndex
CREATE INDEX "workflow_event_module_entityType_entityId_idx" ON "workflow_event"("module", "entityType", "entityId");

-- CreateIndex
CREATE INDEX "workflow_event_actorId_idx" ON "workflow_event"("actorId");

-- CreateIndex
CREATE INDEX "workflow_event_createdAt_idx" ON "workflow_event"("createdAt");

-- CreateIndex
CREATE INDEX "wf_instance_entityType_currentStatus_idx" ON "wf_instance"("entityType", "currentStatus");

-- CreateIndex
CREATE UNIQUE INDEX "wf_instance_entityType_entityId_key" ON "wf_instance"("entityType", "entityId");

-- CreateIndex
CREATE INDEX "wf_step_instanceId_idx" ON "wf_step"("instanceId");

-- CreateIndex
CREATE INDEX "wf_approval_instanceId_status_idx" ON "wf_approval"("instanceId", "status");

-- CreateIndex
CREATE UNIQUE INDEX "product_request_inventoryId_key" ON "product_request"("inventoryId");

-- CreateIndex
CREATE UNIQUE INDEX "inventory_request_requestNumber_key" ON "inventory_request"("requestNumber");

-- CreateIndex
CREATE UNIQUE INDEX "inventory_request_procurementId_key" ON "inventory_request"("procurementId");

-- CreateIndex
CREATE UNIQUE INDEX "inventory_request_adjustmentId_key" ON "inventory_request"("adjustmentId");

-- CreateIndex
CREATE UNIQUE INDEX "inventory_edit_request_editRequestNumber_key" ON "inventory_edit_request"("editRequestNumber");

-- CreateIndex
CREATE UNIQUE INDEX "inventory_edit_request_adjustmentId_key" ON "inventory_edit_request"("adjustmentId");

-- CreateIndex
CREATE UNIQUE INDEX "inventory_edit_request_procurementId_key" ON "inventory_edit_request"("procurementId");

-- CreateIndex
CREATE UNIQUE INDEX "pricing_config_name_key" ON "pricing_config"("name");

-- CreateIndex
CREATE UNIQUE INDEX "delivery_config_name_key" ON "delivery_config"("name");

-- CreateIndex
CREATE UNIQUE INDEX "transport_config_name_key" ON "transport_config"("name");

-- CreateIndex
CREATE UNIQUE INDEX "workflow_config_name_key" ON "workflow_config"("name");

-- CreateIndex
CREATE UNIQUE INDEX "system_config_key_key" ON "system_config"("key");

-- CreateIndex
CREATE UNIQUE INDEX "ecommerce_pricing_rule_name_key" ON "ecommerce_pricing_rule"("name");

-- CreateIndex
CREATE UNIQUE INDEX "ecommerce_pricing_rule_code_key" ON "ecommerce_pricing_rule"("code");

-- CreateIndex
CREATE UNIQUE INDEX "rounding_rule_name_key" ON "rounding_rule"("name");

-- CreateIndex
CREATE UNIQUE INDEX "rounding_rule_code_key" ON "rounding_rule"("code");

-- CreateIndex
CREATE UNIQUE INDEX "ecommerce_delivery_rule_code_key" ON "ecommerce_delivery_rule"("code");

-- CreateIndex
CREATE INDEX "order_source_idx" ON "order"("source");

-- AddForeignKey
ALTER TABLE "order" ADD CONSTRAINT "order_cutoffRuleId_fkey" FOREIGN KEY ("cutoffRuleId") REFERENCES "delivery_cutoff_rule"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "cart" ADD CONSTRAINT "cart_customerId_fkey" FOREIGN KEY ("customerId") REFERENCES "customer"("customerId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "cart_item" ADD CONSTRAINT "cart_item_cartId_fkey" FOREIGN KEY ("cartId") REFERENCES "cart"("cartId") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "cart_item" ADD CONSTRAINT "cart_item_inventoryId_fkey" FOREIGN KEY ("inventoryId") REFERENCES "storeInventory"("inventoryId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "order_request" ADD CONSTRAINT "order_request_customerId_fkey" FOREIGN KEY ("customerId") REFERENCES "customer"("customerId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "order_request" ADD CONSTRAINT "order_request_quotationId_fkey" FOREIGN KEY ("quotationId") REFERENCES "quotation"("quotationId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "order_request" ADD CONSTRAINT "order_request_proformaId_fkey" FOREIGN KEY ("proformaId") REFERENCES "order_proforma"("proformaId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "order_request" ADD CONSTRAINT "order_request_orderId_fkey" FOREIGN KEY ("orderId") REFERENCES "order"("orderId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "order_request_item" ADD CONSTRAINT "order_request_item_requestId_fkey" FOREIGN KEY ("requestId") REFERENCES "order_request"("requestId") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "order_request_item" ADD CONSTRAINT "order_request_item_inventoryId_fkey" FOREIGN KEY ("inventoryId") REFERENCES "storeInventory"("inventoryId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "order_request_step" ADD CONSTRAINT "order_request_step_requestId_fkey" FOREIGN KEY ("requestId") REFERENCES "order_request"("requestId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "order_proforma" ADD CONSTRAINT "order_proforma_customerId_fkey" FOREIGN KEY ("customerId") REFERENCES "customer"("customerId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "order_proforma" ADD CONSTRAINT "order_proforma_pricingConfigId_fkey" FOREIGN KEY ("pricingConfigId") REFERENCES "pricing_config"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "order_proforma_item" ADD CONSTRAINT "order_proforma_item_proformaId_fkey" FOREIGN KEY ("proformaId") REFERENCES "order_proforma"("proformaId") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "order_proforma_item" ADD CONSTRAINT "order_proforma_item_inventoryId_fkey" FOREIGN KEY ("inventoryId") REFERENCES "storeInventory"("inventoryId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "quotation_bid_item" ADD CONSTRAINT "quotation_bid_item_bidId_fkey" FOREIGN KEY ("bidId") REFERENCES "quotation_bid"("bidId") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "quotation_bid_item" ADD CONSTRAINT "quotation_bid_item_inventoryId_fkey" FOREIGN KEY ("inventoryId") REFERENCES "storeInventory"("inventoryId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rfq_recipient" ADD CONSTRAINT "rfq_recipient_quotationId_fkey" FOREIGN KEY ("quotationId") REFERENCES "quotation"("quotationId") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rfq_recipient" ADD CONSTRAINT "rfq_recipient_supplierId_fkey" FOREIGN KEY ("supplierId") REFERENCES "supplier"("supplierId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "invoice_item" ADD CONSTRAINT "invoice_item_invoiceId_fkey" FOREIGN KEY ("invoiceId") REFERENCES "invoice"("invoiceId") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "invoice_item" ADD CONSTRAINT "invoice_item_purchaseOrderItemId_fkey" FOREIGN KEY ("purchaseOrderItemId") REFERENCES "purchase_order_item"("poItemId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "payment_record" ADD CONSTRAINT "payment_record_orderId_fkey" FOREIGN KEY ("orderId") REFERENCES "order"("orderId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "payment_attempt" ADD CONSTRAINT "payment_attempt_paymentId_fkey" FOREIGN KEY ("paymentId") REFERENCES "payment_record"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "reconciliation_log" ADD CONSTRAINT "reconciliation_log_paymentId_fkey" FOREIGN KEY ("paymentId") REFERENCES "payment_record"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "refund_record" ADD CONSTRAINT "refund_record_paymentId_fkey" FOREIGN KEY ("paymentId") REFERENCES "payment_record"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fallback_payment" ADD CONSTRAINT "fallback_payment_orderId_fkey" FOREIGN KEY ("orderId") REFERENCES "order"("orderId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fallback_payment" ADD CONSTRAINT "fallback_payment_originalPaymentId_fkey" FOREIGN KEY ("originalPaymentId") REFERENCES "payment_record"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "website_item" ADD CONSTRAINT "website_item_sectionId_fkey" FOREIGN KEY ("sectionId") REFERENCES "website_section"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "product_review" ADD CONSTRAINT "product_review_inventoryId_fkey" FOREIGN KEY ("inventoryId") REFERENCES "storeInventory"("inventoryId") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "product_review" ADD CONSTRAINT "product_review_customerId_fkey" FOREIGN KEY ("customerId") REFERENCES "customer"("customerId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "procurement_request" ADD CONSTRAINT "procurement_request_quotationId_fkey" FOREIGN KEY ("quotationId") REFERENCES "quotation"("quotationId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "procurement_request_item" ADD CONSTRAINT "procurement_request_item_procurementId_fkey" FOREIGN KEY ("procurementId") REFERENCES "procurement_request"("procurementId") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "procurement_request_item" ADD CONSTRAINT "procurement_request_item_inventoryId_fkey" FOREIGN KEY ("inventoryId") REFERENCES "storeInventory"("inventoryId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "procurement_step" ADD CONSTRAINT "procurement_step_procurementId_fkey" FOREIGN KEY ("procurementId") REFERENCES "procurement_request"("procurementId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "order_step" ADD CONSTRAINT "order_step_orderId_fkey" FOREIGN KEY ("orderId") REFERENCES "order"("orderId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "stock_transaction" ADD CONSTRAINT "stock_transaction_inventoryId_fkey" FOREIGN KEY ("inventoryId") REFERENCES "storeInventory"("inventoryId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "stock_transaction" ADD CONSTRAINT "stock_transaction_batchId_fkey" FOREIGN KEY ("batchId") REFERENCES "batch"("batchId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "disposal_item" ADD CONSTRAINT "disposal_item_disposalId_fkey" FOREIGN KEY ("disposalId") REFERENCES "disposal_request"("disposalId") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "disposal_item" ADD CONSTRAINT "disposal_item_inventoryId_fkey" FOREIGN KEY ("inventoryId") REFERENCES "storeInventory"("inventoryId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "adjustment_item" ADD CONSTRAINT "adjustment_item_adjustmentId_fkey" FOREIGN KEY ("adjustmentId") REFERENCES "adjustment_request"("adjustmentId") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "adjustment_item" ADD CONSTRAINT "adjustment_item_inventoryId_fkey" FOREIGN KEY ("inventoryId") REFERENCES "storeInventory"("inventoryId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "workflow_approval" ADD CONSTRAINT "workflow_approval_procurementId_fkey" FOREIGN KEY ("procurementId") REFERENCES "procurement_request"("procurementId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "workflow_approval" ADD CONSTRAINT "workflow_approval_disposalId_fkey" FOREIGN KEY ("disposalId") REFERENCES "disposal_request"("disposalId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "workflow_approval" ADD CONSTRAINT "workflow_approval_adjustmentId_fkey" FOREIGN KEY ("adjustmentId") REFERENCES "adjustment_request"("adjustmentId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "workflow_approval" ADD CONSTRAINT "workflow_approval_deletionId_fkey" FOREIGN KEY ("deletionId") REFERENCES "deletion_request"("deletionId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "workflow_approval" ADD CONSTRAINT "workflow_approval_orderId_fkey" FOREIGN KEY ("orderId") REFERENCES "order"("orderId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "order_fulfillment" ADD CONSTRAINT "order_fulfillment_orderId_fkey" FOREIGN KEY ("orderId") REFERENCES "order"("orderId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fulfillment_item" ADD CONSTRAINT "fulfillment_item_fulfillmentId_fkey" FOREIGN KEY ("fulfillmentId") REFERENCES "order_fulfillment"("fulfillmentId") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fulfillment_step" ADD CONSTRAINT "fulfillment_step_fulfillmentId_fkey" FOREIGN KEY ("fulfillmentId") REFERENCES "order_fulfillment"("fulfillmentId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "wf_step" ADD CONSTRAINT "wf_step_instanceId_fkey" FOREIGN KEY ("instanceId") REFERENCES "wf_instance"("instanceId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "wf_approval" ADD CONSTRAINT "wf_approval_instanceId_fkey" FOREIGN KEY ("instanceId") REFERENCES "wf_instance"("instanceId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "product_request" ADD CONSTRAINT "product_request_categoryId_fkey" FOREIGN KEY ("categoryId") REFERENCES "productCategory"("categoryId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "product_request" ADD CONSTRAINT "product_request_supplierId_fkey" FOREIGN KEY ("supplierId") REFERENCES "supplier"("supplierId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "product_request" ADD CONSTRAINT "product_request_unitId_fkey" FOREIGN KEY ("unitId") REFERENCES "unitgroups"("unitId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "product_request" ADD CONSTRAINT "product_request_inventoryId_fkey" FOREIGN KEY ("inventoryId") REFERENCES "storeInventory"("inventoryId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "product_request" ADD CONSTRAINT "product_request_requestedById_fkey" FOREIGN KEY ("requestedById") REFERENCES "employee"("userID") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "inventory_request" ADD CONSTRAINT "inventory_request_inventoryId_fkey" FOREIGN KEY ("inventoryId") REFERENCES "storeInventory"("inventoryId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "inventory_request" ADD CONSTRAINT "inventory_request_categoryId_fkey" FOREIGN KEY ("categoryId") REFERENCES "productCategory"("categoryId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "inventory_request" ADD CONSTRAINT "inventory_request_supplierId_fkey" FOREIGN KEY ("supplierId") REFERENCES "supplier"("supplierId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "inventory_request" ADD CONSTRAINT "inventory_request_unitId_fkey" FOREIGN KEY ("unitId") REFERENCES "unitgroups"("unitId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "inventory_request" ADD CONSTRAINT "inventory_request_procurementId_fkey" FOREIGN KEY ("procurementId") REFERENCES "procurement_request"("procurementId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "inventory_request" ADD CONSTRAINT "inventory_request_adjustmentId_fkey" FOREIGN KEY ("adjustmentId") REFERENCES "adjustment_request"("adjustmentId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "inventory_request" ADD CONSTRAINT "inventory_request_requestedById_fkey" FOREIGN KEY ("requestedById") REFERENCES "employee"("userID") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "inventory_edit_request" ADD CONSTRAINT "inventory_edit_request_inventoryId_fkey" FOREIGN KEY ("inventoryId") REFERENCES "storeInventory"("inventoryId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "inventory_edit_request" ADD CONSTRAINT "inventory_edit_request_adjustmentId_fkey" FOREIGN KEY ("adjustmentId") REFERENCES "adjustment_request"("adjustmentId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "inventory_edit_request" ADD CONSTRAINT "inventory_edit_request_procurementId_fkey" FOREIGN KEY ("procurementId") REFERENCES "procurement_request"("procurementId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "inventory_edit_request" ADD CONSTRAINT "inventory_edit_request_requestedById_fkey" FOREIGN KEY ("requestedById") REFERENCES "employee"("userID") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "shipment_step" ADD CONSTRAINT "shipment_step_shipmentId_fkey" FOREIGN KEY ("shipmentId") REFERENCES "shipment"("shipmentId") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ecommerce_pricing_rule" ADD CONSTRAINT "ecommerce_pricing_rule_roundingRuleId_fkey" FOREIGN KEY ("roundingRuleId") REFERENCES "rounding_rule"("id") ON DELETE SET NULL ON UPDATE CASCADE;
