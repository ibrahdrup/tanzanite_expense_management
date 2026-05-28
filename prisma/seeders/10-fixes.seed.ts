import type { PrismaClient } from '@prisma/client'
import { logStep, resetSerialSequence } from '../utils/seed-helpers'

// Reset auto-increment sequences so new records don't conflict with manually-seeded IDs.
// Also handles any one-off data migrations that are safe to re-run (idempotent).
export async function seedFixes(prisma: PrismaClient) {
  logStep('10 fixes')

  await Promise.all([
    resetSerialSequence(prisma, 'productCategory',    'categoryId'),
    resetSerialSequence(prisma, 'status',             'statusId'),
    resetSerialSequence(prisma, 'gender',             'genderId'),
    resetSerialSequence(prisma, 'marital_status',     'marital_status_id'),
    resetSerialSequence(prisma, 'TransactionEndPoint','endPointId'),
    resetSerialSequence(prisma, 'transaction_type',   'transactionTypeId'),
    // transport_rule + delivery_cutoff_rule use auto-increment only (no manual IDs) — no reset needed
  ])

  // ── Stale record cleanup (from superseded seeder versions) ────────────────
  // Remove old `default` PricingConfig (2% profit) — replaced by `standard` / `fast_moving`
  await prisma.pricingConfig.deleteMany({ where: { name: 'default' } })

  // Remove duplicate `STANDARD (Global Default)` PricingModel — replaced by `STANDARD`
  await prisma.pricingModel.deleteMany({ where: { name: 'STANDARD (Global Default)' } })

  // Remove stale zero-rate TransportRule inserted by old seeder 06
  await prisma.transportRule.deleteMany({ where: { name: 'Dar es Salaam Delivery', baseRate: 0 } })

  // Remove duplicate DeliveryCutoffRules — keep the most recent one (highest id)
  const cutoffRules = await prisma.deliveryCutoffRule.findMany({ where: { name: 'Standard Cutoff' }, orderBy: { id: 'desc' } })
  if (cutoffRules.length > 1) {
    await prisma.deliveryCutoffRule.deleteMany({ where: { id: { in: cutoffRules.slice(1).map(r => r.id) } } })
  }

  // Migrate legacy category names → current taxonomy.
  // Fetch targets and old categories in parallel, then re-parent in parallel.
  const renames = [
    { from: 'Food',    to: 'Fast Moving Commodities' },
    { from: 'Grocery', to: 'Groceries' },
  ]

  const [targets, olds] = await Promise.all([
    prisma.productCategory.findMany({
      where:  { name: { in: renames.map(r => r.to) } },
      select: { name: true, categoryId: true },
    }),
    prisma.productCategory.findMany({
      where:  { name: { in: renames.map(r => r.from) } },
      select: { name: true, categoryId: true },
    }),
  ])

  const targetMap = new Map(targets.map(t => [t.name, t.categoryId]))
  const oldMap    = new Map(olds.map(o => [o.name, o.categoryId]))

  await Promise.all(
    renames
      .map(r => ({ fromId: oldMap.get(r.from), toId: targetMap.get(r.to) }))
      .filter((m): m is { fromId: number; toId: number } => m.fromId != null && m.toId != null)
      .map(m =>
        prisma.storeInventory.updateMany({
          where: { categoryId: m.fromId },
          data:  { categoryId: m.toId },
        })
      )
  )
}
