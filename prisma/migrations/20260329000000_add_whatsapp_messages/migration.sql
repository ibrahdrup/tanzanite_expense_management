-- CreateTable
CREATE TABLE IF NOT EXISTS "whatsapp_messages" (
    "id"                TEXT        NOT NULL,
    "phoneNumber"       TEXT        NOT NULL,
    "direction"         TEXT        NOT NULL,
    "message"           TEXT        NOT NULL,
    "status"            TEXT        NOT NULL,
    "provider"          TEXT        NOT NULL DEFAULT 'meta',
    "providerMessageId" TEXT,
    "metadata"          JSONB,
    "createdAt"         TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt"         TIMESTAMP(3) NOT NULL,

    CONSTRAINT "whatsapp_messages_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX IF NOT EXISTS "whatsapp_messages_phoneNumber_idx" ON "whatsapp_messages"("phoneNumber");

-- CreateIndex
CREATE INDEX IF NOT EXISTS "whatsapp_messages_status_idx" ON "whatsapp_messages"("status");

-- CreateIndex
CREATE INDEX IF NOT EXISTS "whatsapp_messages_providerMessageId_idx" ON "whatsapp_messages"("providerMessageId");
