-- CreateTable: ApprovalPolicy
CREATE TABLE "approval_policy" (
    "policyId"    SERIAL PRIMARY KEY,
    "entityType"  TEXT NOT NULL,
    "name"        TEXT NOT NULL,
    "description" TEXT,
    "isActive"    BOOLEAN NOT NULL DEFAULT true,
    "minAmount"   DECIMAL(14,2),
    "maxAmount"   DECIMAL(14,2),
    "createdAt"   TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt"   TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "approval_policy_entityType_name_key" UNIQUE ("entityType", "name")
);

-- CreateTable: ApprovalLevel
CREATE TABLE "approval_level" (
    "levelId"           SERIAL PRIMARY KEY,
    "policyId"          INTEGER NOT NULL,
    "levelNumber"       INTEGER NOT NULL,
    "roleDescription"   TEXT NOT NULL,
    "label"             TEXT NOT NULL,
    "slaHours"          INTEGER NOT NULL DEFAULT 24,
    "allowSelfApproval" BOOLEAN NOT NULL DEFAULT false,
    "notifyChannels"    TEXT[]  NOT NULL DEFAULT '{"in_app"}',
    CONSTRAINT "approval_level_policyId_levelNumber_key" UNIQUE ("policyId", "levelNumber"),
    CONSTRAINT "approval_level_policyId_fkey" FOREIGN KEY ("policyId")
        REFERENCES "approval_policy"("policyId") ON DELETE CASCADE
);

-- CreateTable: ApprovalLevelDecision
CREATE TABLE "approval_level_decision" (
    "decisionId"   SERIAL PRIMARY KEY,
    "approvalId"   INTEGER NOT NULL,
    "levelId"      INTEGER NOT NULL,
    "levelNumber"  INTEGER NOT NULL,
    "decidedById"  INTEGER,
    "status"       TEXT NOT NULL DEFAULT 'pending',
    "remarks"      TEXT,
    "decidedAt"    TIMESTAMP(3),
    "slaDeadline"  TIMESTAMP(3),
    "createdAt"    TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX "approval_level_decision_approvalId_levelNumber_idx" ON "approval_level_decision"("approvalId", "levelNumber");

-- CreateTable: Notification
CREATE TABLE "notification" (
    "notificationId" SERIAL PRIMARY KEY,
    "recipientId"    INTEGER NOT NULL,
    "type"           TEXT NOT NULL,
    "title"          TEXT NOT NULL,
    "body"           TEXT NOT NULL,
    "entityType"     TEXT,
    "entityId"       INTEGER,
    "isRead"         BOOLEAN NOT NULL DEFAULT false,
    "readAt"         TIMESTAMP(3),
    "metadata"       JSONB,
    "createdAt"      TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX "notification_recipientId_isRead_idx"  ON "notification"("recipientId", "isRead");
CREATE INDEX "notification_recipientId_createdAt_idx" ON "notification"("recipientId", "createdAt");
