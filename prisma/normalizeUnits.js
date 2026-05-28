/**
 * One-time script: normalize unit aliases in the DB.
 *
 * Merges variant unit rows (Pcs, Ltr, Ctn, gm, etc.) into canonical codes,
 * re-pointing all storeInventory and supplierProduct references, then soft-deletes
 * the duplicate rows.
 *
 * Run once after deploying the packaging-fields migration:
 *   node prisma/normalizeUnits.js
 */

import prisma from "../prisma/client.js"

// Maps any alias or variant to its canonical code
const ALIASES = {
  "pcs":    "pcs", "pc":     "pcs", "piece":  "pcs", "pieces": "pcs",
  "Pcs":    "pcs", "PCS":    "pcs",
  "ltr":    "l",   "liter":  "l",   "litre":  "l",   "L":      "l",
  "Ltr":    "l",
  "ctn":    "carton", "Ctn": "carton", "CTN":  "carton",
  "kgs":    "kg",  "KG":     "kg",   "Kg":     "kg",
  "gm":     "g",   "GM":     "g",    "gram":   "g",   "grams":  "g",
  "mls":    "ml",  "ML":     "ml",
  "unit":   "pcs", "Unit":   "pcs",  "UNIT":   "pcs",
}

async function run() {
  console.log("=== Unit normalizer ===\n")

  // Load all non-deleted units
  const allUnits = await prisma.unitGroup.findMany({ where: { deletedAt: null } })
  console.log(`Found ${allUnits.length} active unit(s)`)

  // Build a map of canonical code → unitId (prefer existing canonical rows)
  const canonicalMap = new Map() // code → unitId

  // First pass: collect rows whose unitType is already a canonical code
  for (const u of allUnits) {
    const code = u.unitType?.toLowerCase()
    if (!code) continue
    if (!ALIASES[u.unitType] && !canonicalMap.has(code)) {
      // It's a clean canonical name — register it as the keeper
      canonicalMap.set(code, u.unitId)
    }
  }

  // Second pass: identify aliases and their target canonical ids
  const merges = [] // { from: unitId, to: unitId, rawCode: string }
  for (const u of allUnits) {
    if (!u.unitType) continue
    const target = ALIASES[u.unitType]
    if (!target) continue               // not an alias
    const targetId = canonicalMap.get(target)
    if (!targetId) {
      console.warn(`  SKIP ${u.unitType} → ${target}: no canonical row found for "${target}"`)
      continue
    }
    if (targetId === u.unitId) continue // it IS the canonical row
    merges.push({ from: u.unitId, to: targetId, rawCode: u.unitType })
  }

  if (merges.length === 0) {
    console.log("\nNo alias rows to merge. DB is already clean.")
    return
  }

  console.log(`\nMerging ${merges.length} alias row(s):`)
  for (const m of merges) {
    console.log(`  unitId ${m.from} (${m.rawCode}) → unitId ${m.to}`)
  }

  // Process each merge inside a transaction
  for (const { from, to, rawCode } of merges) {
    await prisma.$transaction(async (tx) => {
      // Re-point storeInventory references
      const invCount = await tx.storeInventory.updateMany({
        where: { unitId: from },
        data:  { unitId: to },
      })
      // Re-point supplierProduct references
      const spCount = await tx.supplierProduct.updateMany({
        where: { unitId: from },
        data:  { unitId: to },
      })
      // Soft-delete the alias unit row
      await tx.unitGroup.update({
        where: { unitId: from },
        data:  { deletedAt: new Date() },
      })
      console.log(
        `  Merged ${rawCode} (id=${from}) → id=${to}: ` +
        `${invCount.count} inventory, ${spCount.count} supplier-product rows updated`
      )
    })
  }

  console.log("\nDone.")
}

run()
  .catch(e => { console.error(e); process.exit(1) })
  .finally(() => prisma.$disconnect())
