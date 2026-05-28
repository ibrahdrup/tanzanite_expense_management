ALTER TABLE "productCategory"
ADD COLUMN "parentCategoryId" INTEGER;

ALTER TABLE "productCategory"
ADD CONSTRAINT "productCategory_parentCategoryId_fkey"
FOREIGN KEY ("parentCategoryId")
REFERENCES "productCategory"("categoryId")
ON DELETE SET NULL
ON UPDATE CASCADE;

CREATE INDEX "productCategory_parentCategoryId_idx" ON "productCategory"("parentCategoryId");
