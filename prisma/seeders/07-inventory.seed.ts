import type { PrismaClient } from '@prisma/client'
import { StockTxType } from '@prisma/client'
import {
  normalizePrice,
  inferCategory,
  inferUnit,
  assignPricingModel,
  computeFastMovingPrice,
  computeStandardPrice,
  deriveWholesalePrice,
  deriveMinWholesaleQty,
  logStep,
} from '../utils/seed-helpers'

type StockedProduct = {
  sku: string
  name: string
  quantity: number
  buyingPrice?: number
  sellingPrice?: number
  category?: string
  supplier?: string
  store?: string
  unit?: string
}

const STOCKED_PRODUCTS: StockedProduct[] = [
  // --- Kemet own-brand products (Dar es Salaam / Store 1) ---
  { sku: 'KMT-FED-001', name: 'Kemet Animal Feed (50kg)',      quantity: 300, sellingPrice: 52000, buyingPrice: 35000, category: 'Animal Feed',  supplier: 'Supplier 1', store: 'Store 1' },
  { sku: 'KMT-MET-002', name: 'Kemet Poultry (Whole Chicken)', quantity: 150, sellingPrice: 13000, buyingPrice:  8500, category: 'Meat',          supplier: 'Supplier 1', store: 'Store 1' },
  { sku: 'KMT-MET-001', name: 'Kemet Fresh Beef (1kg)',        quantity: 200, sellingPrice: 14000, buyingPrice:  9000, category: 'Meat',          supplier: 'Supplier 1', store: 'Store 1' },

  // --- Afiya brand (Kibaha) ---
  { sku: 'KMT-BEV-006', name: 'Afiya Berries 400mls',   quantity:  121, sellingPrice: 5400, buyingPrice: 5200, category: 'Beverages', store: 'Kibaha', unit: 'Ctn' },
  { sku: 'KMT-BEV-007', name: 'Afiya Berries 300mls',   quantity: 2394, sellingPrice: 4800, buyingPrice: 4600, category: 'Beverages', store: 'Kibaha', unit: 'Ctn' },
  { sku: 'KMT-BEV-008', name: 'Afiya Orange 300mls',    quantity:   92, sellingPrice: 4800, buyingPrice: 4600, category: 'Beverages', store: 'Kibaha', unit: 'Ctn' },
  { sku: 'KMT-BEV-009', name: 'Afiya Orange 400mls',    quantity:    7, sellingPrice: 5400, buyingPrice: 5200, category: 'Beverages', store: 'Kibaha', unit: 'Ctn' },
  { sku: 'KMT-BEV-010', name: 'Afiya Passion 300mls',   quantity:  120, sellingPrice: 4800, buyingPrice: 4600, category: 'Beverages', store: 'Kibaha', unit: 'Ctn' },
  { sku: 'KMT-BEV-011', name: 'Afiya Passion 400mls',   quantity:  194, sellingPrice: 5400, buyingPrice: 5200, category: 'Beverages', store: 'Kibaha', unit: 'Ctn' },
  { sku: 'KMT-BEV-012', name: 'Afiya Pineapple 400mls', quantity:  193, sellingPrice: 5400, buyingPrice: 5200, category: 'Beverages', store: 'Kibaha', unit: 'Ctn' },
  { sku: 'KMT-BEV-013', name: 'Afiya Pineapple 300mls', quantity:   67, sellingPrice: 4800, buyingPrice: 4600, category: 'Beverages', store: 'Kibaha', unit: 'Ctn' },
  { sku: 'KMT-BEV-014', name: 'Afiya Cola 300mls',      quantity:    0, sellingPrice: 4800, buyingPrice: 4600, category: 'Beverages', store: 'Kibaha', unit: 'Ctn' },
  { sku: 'KMT-BEV-015', name: 'Afiya Cola 400mls',      quantity:    0, sellingPrice: 5400, buyingPrice: 5200, category: 'Beverages', store: 'Kibaha', unit: 'Ctn' },
  { sku: 'KMT-BEV-016', name: 'Afiya Apple 300mls',     quantity:  260, sellingPrice: 4800, buyingPrice: 4600, category: 'Beverages', store: 'Kibaha', unit: 'Ctn' },
  { sku: 'KMT-BEV-017', name: 'Afiya Lemon 300mls',     quantity:  354, sellingPrice: 4800, buyingPrice: 4600, category: 'Beverages', store: 'Kibaha', unit: 'Ctn' },
  { sku: 'KMT-BEV-018', name: 'Afiya Ginger 300mls',    quantity:  326, sellingPrice: 4800, buyingPrice: 4600, category: 'Beverages', store: 'Kibaha', unit: 'Ctn' },
  { sku: 'KMT-BEV-019', name: 'Afiya Jembe 300mls',     quantity:  283, sellingPrice: 4800, buyingPrice: 4600, category: 'Beverages', store: 'Kibaha', unit: 'Ctn' },
  { sku: 'KMT-BEV-020', name: 'Afiya Malt 300mls',      quantity:  134, sellingPrice: 4800, buyingPrice: 4600, category: 'Beverages', store: 'Kibaha', unit: 'Ctn' },
  { sku: 'KMT-BEV-021', name: 'Afiya 1600mls',          quantity:    2, sellingPrice: 3000, buyingPrice: 2900, category: 'Beverages', store: 'Kibaha', unit: 'Ctn' },
  { sku: 'KMT-BEV-022', name: 'Afiya 1000mls',          quantity:  886, sellingPrice: 2300, buyingPrice: 2200, category: 'Beverages', store: 'Kibaha', unit: 'Ctn' },
  { sku: 'KMT-BEV-023', name: 'Afiya 500mls',           quantity:  179, sellingPrice: 3000, buyingPrice: 2800, category: 'Beverages', store: 'Kibaha', unit: 'Ctn' },
  { sku: 'KMT-BEV-024', name: 'Afiya 350mls',           quantity:    0,                                        category: 'Beverages', store: 'Kibaha', unit: 'Ctn' },
  { sku: 'KMT-BEV-025', name: 'Afiya 250mls',           quantity:    0,                                        category: 'Beverages', store: 'Kibaha', unit: 'Ctn' },
  { sku: 'KMT-BEV-026', name: 'Afiya 13ltr',            quantity:  600, sellingPrice: 3500, buyingPrice: 3300, category: 'Water',     store: 'Kibaha', unit: 'Pcs' },

  // --- Kemet Flour (Kibaha) ---
  { sku: 'KMT-FLR-001', name: 'Kemet super Sembe (25kg)', quantity: 473, sellingPrice: 30000, buyingPrice: 29000, store: 'Kibaha', unit: 'Kg' },

  // --- Mo brand (Temeke) ---
  { sku: 'KMT-BEV-001',     name: 'Mo Xtra 400mls',        quantity:   0, sellingPrice: 5700, buyingPrice: 5600, store: 'Temeke', unit: 'Ctn' },
  { sku: 'KMT-BEV-002',     name: 'Mo Xtra 300mls',        quantity: 302, sellingPrice: 4900, buyingPrice: 4800, store: 'Temeke', unit: 'Ctn' },
  { sku: 'KMT-BEV-003',     name: 'Mo masafi 1600mls',     quantity: 500, sellingPrice: 2600, buyingPrice: 2500, store: 'Temeke', unit: 'Ctn' },
  { sku: 'KMT-BEV-004',     name: 'Mo pride',              quantity:  69, sellingPrice: 5200, buyingPrice: 5000, store: 'Temeke', unit: 'Ctn' },
  { sku: 'KMT-BEV-005',     name: 'Mo Bomba 300mls',       quantity:  53, sellingPrice: 4800, buyingPrice: 4600, store: 'Temeke', unit: 'Ctn' },
  { sku: 'KMT-BEV-006-TMK', name: 'Mo Bungo 300mls',       quantity:   0, sellingPrice: 4800, buyingPrice: 4600, store: 'Temeke', unit: 'Ctn' },
  { sku: 'KMT-BEV-007-TMK', name: 'Mo cola 300mls',        quantity:  88, sellingPrice: 4800, buyingPrice: 4600, store: 'Temeke', unit: 'Ctn' },
  { sku: 'KMT-BEV-008-TMK', name: 'Mo malt 300mls',        quantity: 111, sellingPrice: 4800, buyingPrice: 4600, store: 'Temeke', unit: 'Ctn' },
  { sku: 'KMT-BEV-009-TMK', name: 'Mo orange 300mls',      quantity: 180, sellingPrice: 4800, buyingPrice: 4600, store: 'Temeke', unit: 'Ctn' },
  { sku: 'KMT-BEV-010-TMK', name: 'Mo passion 300mls',     quantity: 100, sellingPrice: 4800, buyingPrice: 4600, store: 'Temeke', unit: 'Ctn' },
  { sku: 'KMT-BEV-011-TMK', name: 'Mo pineapple 300mls',   quantity: 100, sellingPrice: 4800, buyingPrice: 4600, store: 'Temeke', unit: 'Ctn' },
  { sku: 'KMT-BEV-012-TMK', name: 'Mo tangawizi 300mls',   quantity: 104, sellingPrice: 4800, buyingPrice: 4600, store: 'Temeke', unit: 'Ctn' },
  { sku: 'KMT-BEV-013-TMK', name: 'Mo Bomba 400mls',       quantity:   0, sellingPrice: 5400, buyingPrice: 5200, store: 'Temeke', unit: 'Ctn' },
  { sku: 'KMT-BEV-014-TMK', name: 'Mo Bungo 400mls',       quantity:   0, sellingPrice: 5400, buyingPrice: 5200, store: 'Temeke', unit: 'Ctn' },
  { sku: 'KMT-BEV-015-TMK', name: 'Mo cola 400mls',        quantity:   0, sellingPrice: 5400, buyingPrice: 5200, store: 'Temeke', unit: 'Ctn' },
  { sku: 'KMT-BEV-016-TMK', name: 'Mo malt 400mls',        quantity:   0, sellingPrice: 5400, buyingPrice: 5200, store: 'Temeke', unit: 'Ctn' },
  { sku: 'KMT-BEV-017-TMK', name: 'Mo orange 400mls',      quantity:   0, sellingPrice: 5400, buyingPrice: 5200, store: 'Temeke', unit: 'Ctn' },
  { sku: 'KMT-BEV-018-TMK', name: 'Mo passion 400mls',     quantity:   0, sellingPrice: 5400, buyingPrice: 5200, store: 'Temeke', unit: 'Ctn' },
  { sku: 'KMT-BEV-019-TMK', name: 'Mo tangawizi 400mls',   quantity:   0, sellingPrice: 5400, buyingPrice: 5200, store: 'Temeke', unit: 'Ctn' },
  { sku: 'KMT-BEV-020-TMK', name: 'Mo pineapple 400mls',   quantity:   0, sellingPrice: 5400, buyingPrice: 5200, store: 'Temeke', unit: 'Ctn' },
]

export async function seedInventory(prisma: PrismaClient) {
  logStep('07 inventory')

  const catNames = [...new Set(STOCKED_PRODUCTS.map(p => p.category ?? inferCategory(p.name)))]
  const supNames = [...new Set(STOCKED_PRODUCTS.map(p => p.supplier ?? 'Supplier 1'))]
  const stoNames = [...new Set(STOCKED_PRODUCTS.map(p => p.store ?? 'Store 1'))]
  const uniNames = [...new Set(STOCKED_PRODUCTS.map(p => p.unit ?? inferUnit(p.name)))]

  const [cats, sups, stos, unis] = await Promise.all([
    prisma.productCategory.findMany({ where: { name: { in: catNames } } }),
    prisma.supplier.findMany({ where: { name: { in: supNames } } }),
    prisma.store.findMany({ where: { name: { in: stoNames } } }),
    prisma.unitGroup.findMany({ where: { unit: { in: uniNames } } }),
  ])

  const catMap = new Map(cats.map(c => [c.name, c]))
  const supMap = new Map(sups.map(s => [s.name, s]))
  const stoMap = new Map(stos.map(s => [s.name, s]))
  const uniMap = new Map(unis.map(u => [u.unit, u]))

  const seenSkus = new Set<string>()

  for (const p of STOCKED_PRODUCTS) {
    const sku = p.sku.trim()
    if (seenSkus.has(sku)) continue
    seenSkus.add(sku)

    const catName = p.category ?? inferCategory(p.name)
    const unitName = p.unit ?? inferUnit(p.name)
    const supplierName = p.supplier ?? 'Supplier 1'
    const storeName = p.store ?? 'Store 1'

    const buyingPrice = p.buyingPrice !== undefined ? normalizePrice(p.buyingPrice) : undefined
    const sellingPrice = p.sellingPrice !== undefined ? normalizePrice(p.sellingPrice) : undefined

    const pricingModel = assignPricingModel({ name: p.name, category: catName })
    const derivedSelling =
      sellingPrice === undefined && (buyingPrice ?? 0) > 0
        ? pricingModel === 'FAST_MOVING'
          ? computeFastMovingPrice(buyingPrice as number)
          : computeStandardPrice(buyingPrice as number)
        : undefined

    const finalSelling = sellingPrice ?? derivedSelling
    const finalWholesale = finalSelling !== undefined ? deriveWholesalePrice(finalSelling) : undefined
    const minWholesaleQty = deriveMinWholesaleQty(unitName, catName)

    const cat = catMap.get(catName)
    const sup = supMap.get(supplierName)
    const sto = stoMap.get(storeName)
    const uni = uniMap.get(unitName)

    const commonData = {
      productName: p.name,
      quantity: p.quantity ?? 0,
      ...(buyingPrice !== undefined ? { buyingPrice } : {}),
      ...(finalSelling !== undefined ? { sellingPrice: finalSelling } : {}),
      ...(finalWholesale !== undefined ? { wholesalePrice: finalWholesale } : {}),
      categoryId: cat?.categoryId ?? null,
      supplierId: sup?.supplierId ?? null,
      storeId: sto?.storeId ?? null,
      unitId: uni?.unitId ?? null,
      minimumWholesaleQty: minWholesaleQty,
      isWholesaleEligible: finalWholesale !== undefined,
    }

    const inventory = await prisma.storeInventory.upsert({
      where: { sku },
      update: commonData,
      create: { sku, uniqueKey: `${sku}-${sto?.storeId ?? 1}`, ...commonData },
    })

    const batch = await prisma.batch.upsert({
      where: { batchNumber: `B-${sku}-INIT` },
      update: {},
      create: { batchNumber: `B-${sku}-INIT`, description: `Initial opening stock for ${p.name}` },
    })

    await prisma.storeInventory.update({
      where: { inventoryId: inventory.inventoryId },
      data: { batchId: batch.batchId },
    })

    const qty = p.quantity ?? 0
    if (qty > 0) {
      const reference = `SEED-OPENING-${sku}`
      const exists = await prisma.stockTransaction.findFirst({
        where: { txType: StockTxType.opening_balance, inventoryId: inventory.inventoryId, reference },
      })
      if (!exists) {
        await prisma.stockTransaction.create({
          data: {
            txType: StockTxType.opening_balance,
            inventoryId: inventory.inventoryId,
            batchId: batch.batchId,
            qtyBefore: 0,
            qtyAfter: qty,
            delta: qty,
            reason: 'Initial seed opening balance',
            reference,
          },
        })
      }
    }
  }
}
