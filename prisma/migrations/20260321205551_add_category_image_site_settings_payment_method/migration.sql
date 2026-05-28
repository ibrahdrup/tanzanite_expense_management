-- AlterTable
ALTER TABLE "order" ADD COLUMN     "paymentMethod" TEXT DEFAULT 'cod';

-- AlterTable
ALTER TABLE "productCategory" ADD COLUMN     "image" TEXT;

-- CreateTable
CREATE TABLE "siteSetting" (
    "key" TEXT NOT NULL,
    "value" TEXT NOT NULL,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "siteSetting_pkey" PRIMARY KEY ("key")
);
