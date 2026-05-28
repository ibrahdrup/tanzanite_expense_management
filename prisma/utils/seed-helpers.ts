import type { PrismaClient } from '@prisma/client'

export function logStep(step: string) {
  console.log(`\n▶ ${step}`)
}

export function getEnv(): Record<string, string | undefined> {
  return (((globalThis as any).process?.env ?? {}) as Record<string, string | undefined>)
}

export function normalizeWhitespace(value: string): string {
  return value.replace(/\s+/g, ' ').trim()
}

export function normalizePrice(value: string | number | null | undefined): number {
  if (value === null || value === undefined) return 0
  if (typeof value === 'number') return value
  const cleaned = value.toString().replace(/,/g, '').trim()
  const num = Number(cleaned)
  return Number.isFinite(num) ? num : 0
}

export function slugify(name: string): string {
  return normalizeWhitespace(name)
    .toLowerCase()
    .replace(/[^\w\s-]/g, '')
    .replace(/[\s_-]+/g, '-')
    .replace(/^-+|-+$/g, '')
}

export function roundTo500(value: number): number {
  return Math.ceil(value / 500) * 500
}

export function computeFastMovingPrice(buyingPrice: number): number {
  const marginPercent = 5
  const platformFeePercent = 1.1
  const transportPercent = 1
  const sellingPriceBase =
    buyingPrice +
    buyingPrice * ((marginPercent - platformFeePercent) / 100) +
    buyingPrice * (transportPercent / 100)
  return roundTo500(sellingPriceBase)
}

export function computeStandardPrice(buyingPrice: number): number {
  const marginPercent = 15
  const platformFeePercent = 1.1
  const sellingPriceBase = buyingPrice / (1 - ((marginPercent + platformFeePercent) / 100))
  return roundTo500(sellingPriceBase)
}

export type PricingModelName = 'FAST_MOVING' | 'STANDARD'

export function assignPricingModel(input: { name: string; category?: string | null }): PricingModelName {
  const name = input.name.toLowerCase()
  const category = (input.category ?? '').toLowerCase()
  if (category.includes('beverages') || category.includes('water') || category.includes('fast moving')) return 'FAST_MOVING'
  if (name.includes('afiya') || name.startsWith('mo ') || name.includes(' drink') || name.includes('water')) return 'FAST_MOVING'
  return 'STANDARD'
}

export function deriveWholesalePrice(sellingPrice: number): number {
  return Math.floor(sellingPrice * 0.95)
}

export function deriveMinWholesaleQty(unit: string, category?: string | null): number {
  const u = unit.toLowerCase()
  if (u === 'ctn') return 5
  if (u === 'kg') return 2
  const c = (category ?? '').toLowerCase()
  if (c.includes('meat') || c.includes('feed')) return 5
  return 3
}

export function inferCategory(name: string): string {
  const n = name.toLowerCase()
  if (n.includes('water')) return 'Water'
  if (
    n.includes('juice') ||
    n.includes('drink') ||
    n.includes('cola') ||
    n.includes('malt') ||
    n.includes('orange') ||
    n.includes('passion') ||
    n.includes('pineapple') ||
    n.includes('berries') ||
    n.includes('apple') ||
    n.includes('lemon') ||
    n.includes('ginger') ||
    n.includes('xtra') ||
    n.includes('bomba') ||
    n.includes('bungo')
  ) return 'Beverages'
  if (n.includes('chicken') || n.includes('beef') || n.includes('meat') || n.includes('poultry')) return 'Meat'
  if (n.includes('feed')) return 'Animal Feed'
  if (n.includes('sembe') || n.includes('flour') || n.includes('hbf') || n.includes('biscuit flour')) return 'Flour'
  if (n.includes('oil') || n.includes('margarine')) return 'Edible Oil'
  if (n.includes('soap') || n.includes('shampoo') || n.includes('beauty') || n.includes('avocado') || n.includes('rose') || n.includes('anti-bacterial')) {
    return 'Soap & Personal Care'
  }
  if (n.includes('halisi') || n.includes('washing powder') || n.includes('detergent') || n.includes('starlight') || n.includes('boom')) return 'Detergents'
  if (n.includes('batteries') || n.includes('viberiti') || n.includes('tambi') || n.includes('protector') || n.includes('anuja') || n.includes('matches')) return 'Household Items'
  return 'Uncategorized'
}

export function inferUnit(name: string): string {
  const n = name.toLowerCase()
  if (n.includes('oil')) return 'Ltr'
  if (n.includes('flour') || n.includes('feed') || n.includes('hbf') || n.includes('kg')) return 'Kg'
  if (n.includes('water') || n.includes('ml') || n.includes('ltr')) return 'Pcs'
  if (n.includes('pack')) return 'Pack'
  return 'Unit'
}

export function inferDescription(name: string): string {
  return `Premium ${normalizeWhitespace(name)} supplied by Kemet Ecommerce.`
}

export function stableDropshipSku(name: string): string {
  return `DROP-${slugify(name).toUpperCase()}`
}

export async function resetSerialSequence(prisma: PrismaClient, table: string, column: string) {
  const sql = `SELECT setval(pg_get_serial_sequence('"${table}"','${column}'), (SELECT GREATEST(COALESCE(MAX("${column}"), 1), 1) FROM "${table}"), true);`
  await prisma.$executeRawUnsafe(sql)
}

export async function ensurePricingModel(
  prisma: PrismaClient,
  data: {
    name: string
    strategy: any
    value: number
    applyTo: any
    categoryId?: number | null
    supplierId?: number | null
    priority: number
    description?: string | null
  }
) {
  const existing = await prisma.pricingModel.findFirst({
    where: {
      name: data.name,
      applyTo: data.applyTo,
      categoryId: data.categoryId ?? null,
      supplierId: data.supplierId ?? null,
      deletedAt: null,
    } as any,
  })

  if (existing) {
    return await prisma.pricingModel.update({
      where: { pricingModelId: existing.pricingModelId },
      data: {
        strategy: data.strategy,
        value: data.value,
        isActive: true,
        priority: data.priority,
        description: data.description ?? null,
      },
    })
  }

  return await prisma.pricingModel.create({
    data: {
      name: data.name,
      strategy: data.strategy,
      value: data.value,
      applyTo: data.applyTo,
      categoryId: data.categoryId ?? null,
      supplierId: data.supplierId ?? null,
      isActive: true,
      priority: data.priority,
      description: data.description ?? null,
    },
  })
}
