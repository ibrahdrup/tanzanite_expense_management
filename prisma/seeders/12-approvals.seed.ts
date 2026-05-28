import type { PrismaClient } from '@prisma/client'
import { logStep } from '../utils/seed-helpers'

/**
 * Approval Policies seed
 * ───────────────────────
 * Defines the multi-level approval chains for each entity type in the system.
 *
 * Structure:
 *   ApprovalPolicy  — governs a specific entity type (optionally within an amount range)
 *     └─ ApprovalLevel  — one level: who approves it, SLA, notification channels
 *
 * Roles referenced must match Role.description values seeded in 02-auth.seed.ts
 */

type LevelSeed = {
  levelNumber:      number
  roleDescription:  string
  label:            string
  slaHours:         number
  allowSelfApproval:boolean
  notifyChannels:   string[]
}

type PolicySeed = {
  entityType:  string
  name:        string
  description: string
  minAmount?:  number
  maxAmount?:  number
  levels:      LevelSeed[]
}

const POLICIES: PolicySeed[] = [

  // ── Procurement Request ───────────────────────────────────────────────────
  {
    entityType:  "procurement_request",
    name:        "Standard Procurement Approval",
    description: "Procurement requests below TZS 1,000,000 — Operations Manager only",
    maxAmount:   1_000_000,
    levels: [
      {
        levelNumber:       1,
        roleDescription:   "Operations Manager",
        label:             "Operations Manager Review",
        slaHours:          24,
        allowSelfApproval: false,
        notifyChannels:    ["in_app"],
      },
    ],
  },
  {
    entityType:  "procurement_request",
    name:        "High-Value Procurement Approval",
    description: "Procurement requests above TZS 1,000,000 — two-level approval",
    minAmount:   1_000_001,
    levels: [
      {
        levelNumber:       1,
        roleDescription:   "Operations Manager",
        label:             "Operations Manager Review",
        slaHours:          24,
        allowSelfApproval: false,
        notifyChannels:    ["in_app"],
      },
      {
        levelNumber:       2,
        roleDescription:   "Admin",
        label:             "Admin Final Approval",
        slaHours:          24,
        allowSelfApproval: false,
        notifyChannels:    ["in_app"],
      },
    ],
  },

  // ── Supplier Selection (Proforma / PO) ────────────────────────────────────
  {
    entityType:  "supplier_selection",
    name:        "Supplier Selection Approval",
    description: "Selecting a supplier on a quotation/proforma",
    levels: [
      {
        levelNumber:       1,
        roleDescription:   "Procurement Officer",
        label:             "Procurement Officer Validation",
        slaHours:          8,
        allowSelfApproval: false,
        notifyChannels:    ["in_app"],
      },
      {
        levelNumber:       2,
        roleDescription:   "Operations Manager",
        label:             "Operations Manager Approval",
        slaHours:          24,
        allowSelfApproval: false,
        notifyChannels:    ["in_app"],
      },
    ],
  },

  // ── Proforma Approval ─────────────────────────────────────────────────────
  {
    entityType:  "proforma_approval",
    name:        "Proforma Approval",
    description: "Internal approval before issuing a proforma to a customer",
    levels: [
      {
        levelNumber:       1,
        roleDescription:   "Sales Agent",
        label:             "Sales Review",
        slaHours:          4,
        allowSelfApproval: false,
        notifyChannels:    ["in_app"],
      },
      {
        levelNumber:       2,
        roleDescription:   "Operations Manager",
        label:             "Operations Approval",
        slaHours:          8,
        allowSelfApproval: false,
        notifyChannels:    ["in_app"],
      },
    ],
  },

  // ── Inventory Adjustment ──────────────────────────────────────────────────
  {
    entityType:  "inventory_adjustment",
    name:        "Inventory Adjustment Approval",
    description: "Stock level adjustments must be reviewed before posting",
    levels: [
      {
        levelNumber:       1,
        roleDescription:   "Operations Manager",
        label:             "Operations Manager Review",
        slaHours:          12,
        allowSelfApproval: false,
        notifyChannels:    ["in_app"],
      },
    ],
  },

  // ── Inventory Disposal ────────────────────────────────────────────────────
  {
    entityType:  "inventory_disposal",
    name:        "Inventory Disposal Approval",
    description: "Disposal of stock requires two-level sign-off",
    levels: [
      {
        levelNumber:       1,
        roleDescription:   "Operations Manager",
        label:             "Operations Manager Review",
        slaHours:          24,
        allowSelfApproval: false,
        notifyChannels:    ["in_app"],
      },
      {
        levelNumber:       2,
        roleDescription:   "Admin",
        label:             "Admin Final Approval",
        slaHours:          24,
        allowSelfApproval: false,
        notifyChannels:    ["in_app"],
      },
    ],
  },

  // ── Inventory Deletion ────────────────────────────────────────────────────
  {
    entityType:  "inventory_deletion",
    name:        "Inventory Deletion Approval",
    description: "Permanent deletion requires Admin approval",
    levels: [
      {
        levelNumber:       1,
        roleDescription:   "Admin",
        label:             "Admin Approval",
        slaHours:          24,
        allowSelfApproval: false,
        notifyChannels:    ["in_app"],
      },
    ],
  },

  // ── Price Change ──────────────────────────────────────────────────────────
  {
    entityType:  "price_change",
    name:        "Price Change Approval",
    description: "Pricing model changes require review",
    levels: [
      {
        levelNumber:       1,
        roleDescription:   "Operations Manager",
        label:             "Operations Manager Review",
        slaHours:          12,
        allowSelfApproval: false,
        notifyChannels:    ["in_app"],
      },
    ],
  },
]

export async function seedApprovals(prisma: PrismaClient) {
  logStep('12 approvals')

  for (const policy of POLICIES) {
    // Upsert policy
    const existing = await prisma.approvalPolicy.findFirst({
      where: { entityType: policy.entityType, name: policy.name },
    })

    let policyRecord: { policyId: number }

    if (!existing) {
      policyRecord = await (prisma as any).approvalPolicy.create({
        data: {
          entityType:  policy.entityType,
          name:        policy.name,
          description: policy.description,
          isActive:    true,
          minAmount:   policy.minAmount ?? null,
          maxAmount:   policy.maxAmount ?? null,
        },
        select: { policyId: true },
      })
    } else {
      policyRecord = existing
      await (prisma as any).approvalPolicy.update({
        where: { policyId: existing.policyId },
        data: {
          description: policy.description,
          isActive:    true,
          minAmount:   policy.minAmount ?? null,
          maxAmount:   policy.maxAmount ?? null,
        },
      })
    }

    // Upsert levels
    for (const level of policy.levels) {
      const existingLevel = await (prisma as any).approvalLevel.findFirst({
        where: { policyId: policyRecord.policyId, levelNumber: level.levelNumber },
      })
      if (!existingLevel) {
        await (prisma as any).approvalLevel.create({
          data: {
            policyId:          policyRecord.policyId,
            levelNumber:       level.levelNumber,
            roleDescription:   level.roleDescription,
            label:             level.label,
            slaHours:          level.slaHours,
            allowSelfApproval: level.allowSelfApproval,
            notifyChannels:    level.notifyChannels,
          },
        })
      } else {
        await (prisma as any).approvalLevel.update({
          where: { levelId: existingLevel.levelId },
          data: {
            roleDescription:   level.roleDescription,
            label:             level.label,
            slaHours:          level.slaHours,
            allowSelfApproval: level.allowSelfApproval,
            notifyChannels:    level.notifyChannels,
          },
        })
      }
    }
  }
}
