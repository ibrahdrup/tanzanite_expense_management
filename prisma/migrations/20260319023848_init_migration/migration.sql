-- CreateEnum
CREATE TYPE "product_status" AS ENUM ('Available', 'Reserved', 'Sold', 'Damaged', 'Expired');

-- CreateTable
CREATE TABLE "Files" (
    "id" SERIAL NOT NULL,
    "pdf" TEXT,
    "image" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Files_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ProductSample" (
    "serialNumber" SERIAL NOT NULL,
    "description" TEXT NOT NULL,
    "park" TEXT NOT NULL,
    "quantity" INTEGER NOT NULL,
    "sellingPrice" DECIMAL(10,2) NOT NULL,
    "buyingPrice" DECIMAL(10,2) NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "ProductSample_pkey" PRIMARY KEY ("serialNumber")
);

-- CreateTable
CREATE TABLE "TransactionEndPoint" (
    "endPointId" SERIAL NOT NULL,
    "description" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "TransactionEndPoint_pkey" PRIMARY KEY ("endPointId")
);

-- CreateTable
CREATE TABLE "batch" (
    "batchId" SERIAL NOT NULL,
    "batchNumber" TEXT NOT NULL,
    "expiryDate" TIMESTAMP(3),
    "productionDate" TIMESTAMP(3),
    "description" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "batch_pkey" PRIMARY KEY ("batchId")
);

-- CreateTable
CREATE TABLE "countries" (
    "country_id" SERIAL NOT NULL,
    "country_code" TEXT,
    "country_value" TEXT,
    "country_name" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "countries_pkey" PRIMARY KEY ("country_id")
);

-- CreateTable
CREATE TABLE "employee" (
    "userID" SERIAL NOT NULL,
    "emp_id" TEXT NOT NULL,
    "fname" TEXT,
    "lname" TEXT,
    "email" TEXT,
    "location" TEXT,
    "phone" TEXT,
    "password" TEXT,
    "photo" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "statusId" INTEGER,
    "genderId" INTEGER,
    "marital_status_id" INTEGER,
    "country_id" INTEGER,
    "roleId" INTEGER,

    CONSTRAINT "employee_pkey" PRIMARY KEY ("userID")
);

-- CreateTable
CREATE TABLE "gender" (
    "genderId" SERIAL NOT NULL,
    "description" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "gender_pkey" PRIMARY KEY ("genderId")
);

-- CreateTable
CREATE TABLE "logTables" (
    "logId" SERIAL NOT NULL,
    "emp_id" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "logTables_pkey" PRIMARY KEY ("logId")
);

-- CreateTable
CREATE TABLE "marital_status" (
    "marital_status_id" SERIAL NOT NULL,
    "description" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "marital_status_pkey" PRIMARY KEY ("marital_status_id")
);

-- CreateTable
CREATE TABLE "permi_group" (
    "permi_group_id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "description" TEXT,
    "status" TEXT DEFAULT 'active',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "permi_group_pkey" PRIMARY KEY ("permi_group_id")
);

-- CreateTable
CREATE TABLE "permission" (
    "permission_id" TEXT NOT NULL,
    "name" TEXT,
    "status" TEXT DEFAULT 'active',
    "description" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "permi_group_id" TEXT,

    CONSTRAINT "permission_pkey" PRIMARY KEY ("permission_id")
);

-- CreateTable
CREATE TABLE "product" (
    "productId" SERIAL NOT NULL,
    "inventoryId" INTEGER NOT NULL,
    "barcode" TEXT,
    "serialNumber" TEXT,
    "qrCode" TEXT,
    "status" "product_status" NOT NULL DEFAULT 'Available',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "product_pkey" PRIMARY KEY ("productId")
);

-- CreateTable
CREATE TABLE "productCategory" (
    "categoryId" SERIAL NOT NULL,
    "name" TEXT,
    "description" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "userID" INTEGER,

    CONSTRAINT "productCategory_pkey" PRIMARY KEY ("categoryId")
);

-- CreateTable
CREATE TABLE "role" (
    "roleId" SERIAL NOT NULL,
    "description" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "role_pkey" PRIMARY KEY ("roleId")
);

-- CreateTable
CREATE TABLE "role_permission" (
    "role_permission_id" SERIAL NOT NULL,
    "name" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "roleRoleId" INTEGER,
    "permissionPermissionId" TEXT,

    CONSTRAINT "role_permission_pkey" PRIMARY KEY ("role_permission_id")
);

-- CreateTable
CREATE TABLE "shop" (
    "shopId" SERIAL NOT NULL,
    "name" TEXT,
    "shopDescription" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "userID" INTEGER,
    "statusId" INTEGER,
    "endPointId" INTEGER,

    CONSTRAINT "shop_pkey" PRIMARY KEY ("shopId")
);

-- CreateTable
CREATE TABLE "status" (
    "statusId" SERIAL NOT NULL,
    "name" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "status_pkey" PRIMARY KEY ("statusId")
);

-- CreateTable
CREATE TABLE "store" (
    "storeId" SERIAL NOT NULL,
    "name" TEXT NOT NULL,
    "location" TEXT NOT NULL,
    "emp_id" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "userID" INTEGER,
    "endPointId" INTEGER,

    CONSTRAINT "store_pkey" PRIMARY KEY ("storeId")
);

-- CreateTable
CREATE TABLE "storeInventory" (
    "inventoryId" SERIAL NOT NULL,
    "quantity" DOUBLE PRECISION,
    "sellingPrice" DOUBLE PRECISION,
    "batchNumber" TEXT,
    "expiryDate" TIMESTAMP(3),
    "sku" TEXT NOT NULL,
    "buyingPrice" DOUBLE PRECISION,
    "productName" TEXT,
    "uniqueKey" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "storeId" INTEGER,
    "categoryId" INTEGER,
    "supplierId" INTEGER,
    "statusId" INTEGER,
    "unitId" INTEGER,
    "batchId" INTEGER,

    CONSTRAINT "storeInventory_pkey" PRIMARY KEY ("inventoryId")
);

-- CreateTable
CREATE TABLE "supplier" (
    "supplierId" SERIAL NOT NULL,
    "name" TEXT,
    "location" TEXT,
    "email" TEXT,
    "phone" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "userID" INTEGER,
    "statusId" INTEGER,

    CONSTRAINT "supplier_pkey" PRIMARY KEY ("supplierId")
);

-- CreateTable
CREATE TABLE "tokenTable" (
    "tokenId" SERIAL NOT NULL,
    "name" TEXT,
    "isValid" BOOLEAN,
    "emp_id" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "userID" INTEGER,

    CONSTRAINT "tokenTable_pkey" PRIMARY KEY ("tokenId")
);

-- CreateTable
CREATE TABLE "transaction" (
    "transactionId" SERIAL NOT NULL,
    "description" TEXT,
    "quantity" INTEGER,
    "dateOfTransaction" TIMESTAMP(3),
    "statusId" INTEGER,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "inventoryId" INTEGER,
    "endPointId" INTEGER,
    "transactionTypeId" INTEGER,

    CONSTRAINT "transaction_pkey" PRIMARY KEY ("transactionId")
);

-- CreateTable
CREATE TABLE "transaction_type" (
    "transactionTypeId" SERIAL NOT NULL,
    "name" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "transaction_type_pkey" PRIMARY KEY ("transactionTypeId")
);

-- CreateTable
CREATE TABLE "unitgroups" (
    "unitId" SERIAL NOT NULL,
    "unit" TEXT,
    "unitCount" INTEGER,
    "unitType" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "userID" INTEGER,

    CONSTRAINT "unitgroups_pkey" PRIMARY KEY ("unitId")
);

-- CreateIndex
CREATE UNIQUE INDEX "TransactionEndPoint_description_key" ON "TransactionEndPoint"("description");

-- CreateIndex
CREATE UNIQUE INDEX "batch_batchNumber_key" ON "batch"("batchNumber");

-- CreateIndex
CREATE UNIQUE INDEX "employee_email_key" ON "employee"("email");

-- CreateIndex
CREATE UNIQUE INDEX "role_permission_roleRoleId_permissionPermissionId_key" ON "role_permission"("roleRoleId", "permissionPermissionId");

-- CreateIndex
CREATE UNIQUE INDEX "store_name_key" ON "store"("name");

-- CreateIndex
CREATE UNIQUE INDEX "storeInventory_sku_key" ON "storeInventory"("sku");

-- CreateIndex
CREATE UNIQUE INDEX "storeInventory_uniqueKey_key" ON "storeInventory"("uniqueKey");

-- AddForeignKey
ALTER TABLE "employee" ADD CONSTRAINT "employee_statusId_fkey" FOREIGN KEY ("statusId") REFERENCES "status"("statusId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "employee" ADD CONSTRAINT "employee_genderId_fkey" FOREIGN KEY ("genderId") REFERENCES "gender"("genderId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "employee" ADD CONSTRAINT "employee_marital_status_id_fkey" FOREIGN KEY ("marital_status_id") REFERENCES "marital_status"("marital_status_id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "employee" ADD CONSTRAINT "employee_country_id_fkey" FOREIGN KEY ("country_id") REFERENCES "countries"("country_id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "employee" ADD CONSTRAINT "employee_roleId_fkey" FOREIGN KEY ("roleId") REFERENCES "role"("roleId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "permission" ADD CONSTRAINT "permission_permi_group_id_fkey" FOREIGN KEY ("permi_group_id") REFERENCES "permi_group"("permi_group_id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "product" ADD CONSTRAINT "product_inventoryId_fkey" FOREIGN KEY ("inventoryId") REFERENCES "storeInventory"("inventoryId") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "productCategory" ADD CONSTRAINT "productCategory_userID_fkey" FOREIGN KEY ("userID") REFERENCES "employee"("userID") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "role_permission" ADD CONSTRAINT "role_permission_roleRoleId_fkey" FOREIGN KEY ("roleRoleId") REFERENCES "role"("roleId") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "role_permission" ADD CONSTRAINT "role_permission_permissionPermissionId_fkey" FOREIGN KEY ("permissionPermissionId") REFERENCES "permission"("permission_id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "shop" ADD CONSTRAINT "shop_userID_fkey" FOREIGN KEY ("userID") REFERENCES "employee"("userID") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "shop" ADD CONSTRAINT "shop_statusId_fkey" FOREIGN KEY ("statusId") REFERENCES "status"("statusId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "shop" ADD CONSTRAINT "shop_endPointId_fkey" FOREIGN KEY ("endPointId") REFERENCES "TransactionEndPoint"("endPointId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "store" ADD CONSTRAINT "store_userID_fkey" FOREIGN KEY ("userID") REFERENCES "employee"("userID") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "store" ADD CONSTRAINT "store_endPointId_fkey" FOREIGN KEY ("endPointId") REFERENCES "TransactionEndPoint"("endPointId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "storeInventory" ADD CONSTRAINT "storeInventory_storeId_fkey" FOREIGN KEY ("storeId") REFERENCES "store"("storeId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "storeInventory" ADD CONSTRAINT "storeInventory_categoryId_fkey" FOREIGN KEY ("categoryId") REFERENCES "productCategory"("categoryId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "storeInventory" ADD CONSTRAINT "storeInventory_supplierId_fkey" FOREIGN KEY ("supplierId") REFERENCES "supplier"("supplierId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "storeInventory" ADD CONSTRAINT "storeInventory_statusId_fkey" FOREIGN KEY ("statusId") REFERENCES "status"("statusId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "storeInventory" ADD CONSTRAINT "storeInventory_unitId_fkey" FOREIGN KEY ("unitId") REFERENCES "unitgroups"("unitId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "storeInventory" ADD CONSTRAINT "storeInventory_batchId_fkey" FOREIGN KEY ("batchId") REFERENCES "batch"("batchId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "supplier" ADD CONSTRAINT "supplier_userID_fkey" FOREIGN KEY ("userID") REFERENCES "employee"("userID") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "supplier" ADD CONSTRAINT "supplier_statusId_fkey" FOREIGN KEY ("statusId") REFERENCES "status"("statusId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "tokenTable" ADD CONSTRAINT "tokenTable_userID_fkey" FOREIGN KEY ("userID") REFERENCES "employee"("userID") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "transaction" ADD CONSTRAINT "transaction_statusId_fkey" FOREIGN KEY ("statusId") REFERENCES "status"("statusId") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "transaction" ADD CONSTRAINT "transaction_inventoryId_fkey" FOREIGN KEY ("inventoryId") REFERENCES "storeInventory"("inventoryId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "transaction" ADD CONSTRAINT "transaction_endPointId_fkey" FOREIGN KEY ("endPointId") REFERENCES "TransactionEndPoint"("endPointId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "transaction" ADD CONSTRAINT "transaction_transactionTypeId_fkey" FOREIGN KEY ("transactionTypeId") REFERENCES "transaction_type"("transactionTypeId") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "unitgroups" ADD CONSTRAINT "unitgroups_userID_fkey" FOREIGN KEY ("userID") REFERENCES "employee"("userID") ON DELETE SET NULL ON UPDATE CASCADE;
