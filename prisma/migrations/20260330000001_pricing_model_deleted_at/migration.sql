ALTER TABLE "pricing_model"
ADD COLUMN "deletedAt" TIMESTAMP(3);

CREATE INDEX "pricing_model_deletedAt_idx" ON "pricing_model"("deletedAt");
