import type { PrismaClient } from '@prisma/client'
import { logStep } from '../utils/seed-helpers'

// ─── Rate definitions (single source of truth) ────────────────────────────────
//
//  All percentages stored here. PricingConfig rows are seeded from these.
//  PricingModel values are DERIVED from the config rates so the two stay in sync.
//
//  STANDARD formula  : selling = buying ÷ (1 – (profit + platform) / 100)
//  FAST_MOVING formula: selling = buying + buying × ((profit – platform + transport) / 100)
//  Effective markup  : (selling / buying – 1) × 100  ← this becomes PricingModel.value

const RATES = {
  standard: {
    profitMargin:    15,    // % target margin on selling price
    platformFee:      1.1,  // % platform/marketplace fee deducted from margin
    transport:        0,    // standard items absorb transport elsewhere
    // effective markup = buying ÷ (1 – 0.161) – buying ≈ 19.1% on buying price
    get effectiveMarkup() {
      return parseFloat(
        ((1 / (1 - (this.profitMargin + this.platformFee) / 100) - 1) * 100).toFixed(4)
      )
    },
  },
  fastMoving: {
    profitMargin:     5,    // % target margin (slim — high-volume fast-moving goods)
    platformFee:      1.1,  // % platform fee
    transport:        1,    // % transport margin built into price
    // effective markup = profit – platform + transport = 4.9%
    get effectiveMarkup() {
      return parseFloat(
        (this.profitMargin - this.platformFee + this.transport).toFixed(4)
      )
    },
  },
} as const

function breakdownText(r: { profitMargin: number; platformFee: number; transport: number; effectiveMarkup: number }) {
  const parts = [
    `profit ${r.profitMargin}%`,
    `platform fee ${r.platformFee}%`,
  ]
  if (r.transport > 0) parts.push(`transport ${r.transport}%`)
  return `${parts.join(' + ')} → effective markup ${r.effectiveMarkup}% on buying price`
}

export async function seedPricing(prisma: PrismaClient) {
  logStep('06 pricing')

  // ── Site settings (legacy key-value consumed by old engine) ──────────────
  await prisma.siteSetting.upsert({
    where:  { key: 'targetProfitRate' },
    update: { value: String(RATES.standard.profitMargin / 100) },
    create: { key: 'targetProfitRate', value: String(RATES.standard.profitMargin / 100) },
  })
  await prisma.siteSetting.upsert({
    where:  { key: 'platformFeeRate' },
    update: { value: String(RATES.standard.platformFee / 100) },
    create: { key: 'platformFeeRate', value: String(RATES.standard.platformFee / 100) },
  })

  // ── Rounding rule ─────────────────────────────────────────────────────────
  const roundingRule = await prisma.roundingRule.upsert({
    where:  { code: 'round_500_up' },
    update: { isActive: true },
    create: {
      code:              'round_500_up',
      name:              'Round Up to 500',
      description:       'Rounds prices upward to the nearest TZS 500',
      roundingType:      'banded',
      roundingDirection: 'UP',
      stepSize:          500,
      isDefault:         true,
      isActive:          true,
    },
  })

  // ── PricingConfig → PricingModel (one per pricing strategy) ──────────────
  //
  //  Each PricingConfig holds the raw component rates.
  //  The linked PricingModel stores the derived effective markup + breakdown.
  //  Admin UI can show both: the config for editing rates, the model for the result.

  const configs = [
    {
      config: {
        name:                   'standard',
        description:            `Standard retail pricing — ${breakdownText(RATES.standard)}`,
        profitMarginPercent:    RATES.standard.profitMargin,
        platformFeePercent:     RATES.standard.platformFee,
        transportMarginPercent: RATES.standard.transport,
        isDefault:              true,
        appliesTo:              'all',
      },
      model: {
        name:        'STANDARD',
        strategy:    'markup_percent' as const,
        value:       RATES.standard.effectiveMarkup,
        applyTo:     'all' as const,
        priority:    1,
        description: `Global default pricing. Breakdown: ${breakdownText(RATES.standard)}`,
      },
    },
    {
      config: {
        name:                   'fast_moving',
        description:            `Fast-moving goods pricing — ${breakdownText(RATES.fastMoving)}`,
        profitMarginPercent:    RATES.fastMoving.profitMargin,
        platformFeePercent:     RATES.fastMoving.platformFee,
        transportMarginPercent: RATES.fastMoving.transport,
        isDefault:              false,
        appliesTo:              'category',
      },
      model: {
        name:        'FAST_MOVING',
        strategy:    'markup_percent' as const,
        value:       RATES.fastMoving.effectiveMarkup,
        applyTo:     'all' as const,      // overridden per-category below
        priority:    50,
        description: `Fast-moving / high-volume goods. Breakdown: ${breakdownText(RATES.fastMoving)}`,
      },
    },
  ]

  for (const { config, model } of configs) {
    // 1 — upsert PricingConfig (the rate source)
    await prisma.pricingConfig.upsert({
      where:  { name: config.name },
      update: {
        description:            config.description,
        profitMarginPercent:    config.profitMarginPercent,
        platformFeePercent:     config.platformFeePercent,
        transportMarginPercent: config.transportMarginPercent,
        isDefault:              config.isDefault,
        isActive:               true,
        currency:               'TZS',
        appliesTo:              config.appliesTo,
        // Delivery rates (kemet_delivery)
        baseDeliveryFee:        3000,
        perKmRate:              300,
        perKgRate:              150,
        kemetDeliveryEnabled:   true,
        supplierDeliveryEnabled: true,
        pickupEnabled:          true,
        distanceRules: [
          { label: 'CBD / Ilala',        maxKm: 5,  fee: 3000  },
          { label: 'Inner suburbs',      maxKm: 15, fee: 5000  },
          { label: 'Outer suburbs',      maxKm: 30, fee: 8000  },
          { label: 'Peri-urban / Coast', maxKm: 60, fee: 12000 },
        ],
      },
      create: {
        name:                   config.name,
        description:            config.description,
        profitMarginPercent:    config.profitMarginPercent,
        platformFeePercent:     config.platformFeePercent,
        transportMarginPercent: config.transportMarginPercent,
        isDefault:              config.isDefault,
        isActive:               true,
        currency:               'TZS',
        appliesTo:              config.appliesTo,
        baseDeliveryFee:        3000,
        perKmRate:              300,
        perKgRate:              150,
        kemetDeliveryEnabled:   true,
        supplierDeliveryEnabled: true,
        pickupEnabled:          true,
        distanceRules: [
          { label: 'CBD / Ilala',        maxKm: 5,  fee: 3000  },
          { label: 'Inner suburbs',      maxKm: 15, fee: 5000  },
          { label: 'Outer suburbs',      maxKm: 30, fee: 8000  },
          { label: 'Peri-urban / Coast', maxKm: 60, fee: 12000 },
        ],
      },
    })

    // 2 — upsert global PricingModel derived from the config
    const existingModel = await prisma.pricingModel.findFirst({
      where: { name: model.name, categoryId: null, supplierId: null },
    })
    if (existingModel) {
      await prisma.pricingModel.update({
        where: { pricingModelId: existingModel.pricingModelId },
        data:  { value: model.value, description: model.description, isActive: true },
      })
    } else {
      await prisma.pricingModel.create({
        data: {
          name:        model.name,
          strategy:    model.strategy,
          value:       model.value,
          applyTo:     model.applyTo,
          priority:    model.priority,
          description: model.description,
          isActive:    true,
        },
      })
    }
  }

  // 3 — per-category FAST_MOVING overrides (Beverages, Water, Fast Moving Commodities)
  const fastMovingCategories = ['Beverages', 'Water', 'Fast Moving Commodities']
  for (const catName of fastMovingCategories) {
    const cat = await prisma.productCategory.findFirst({ where: { name: catName } })
    if (!cat) continue

    const modelName = `FAST_MOVING (${catName})`
    const existing  = await prisma.pricingModel.findFirst({
      where: { name: modelName, categoryId: cat.categoryId },
    })
    const desc = `Fast-moving override for ${catName}. Breakdown: ${breakdownText(RATES.fastMoving)}`

    if (existing) {
      await prisma.pricingModel.update({
        where: { pricingModelId: existing.pricingModelId },
        data:  { value: RATES.fastMoving.effectiveMarkup, description: desc, isActive: true },
      })
    } else {
      await prisma.pricingModel.create({
        data: {
          name:        modelName,
          strategy:    'markup_percent',
          value:       RATES.fastMoving.effectiveMarkup,
          applyTo:     'category',
          categoryId:  cat.categoryId,
          priority:    50,
          description: desc,
          isActive:    true,
        },
      })
    }
  }

  // ── EcommercePricingRule (ecommerce checkout layer — same rates) ──────────
  await prisma.ecommercePricingRule.upsert({
    where:  { code: 'default_pricing' },
    update: {
      isActive:        true,
      targetProfitRate: RATES.standard.profitMargin,
      platformFeeRate:  RATES.standard.platformFee,
      roundingEnabled:  true,
      roundingRuleId:   roundingRule.id,
    },
    create: {
      code:             'default_pricing',
      name:             'Default Ecommerce Pricing',
      description:      `Ecommerce checkout pricing. Breakdown: ${breakdownText(RATES.standard)}`,
      targetProfitRate:  RATES.standard.profitMargin,
      platformFeeRate:   RATES.standard.platformFee,
      roundingEnabled:   true,
      roundingRuleId:    roundingRule.id,
      isDefault:         true,
      isActive:          true,
    },
  })

  // ── EcommerceDeliveryRules (transport rules are seeded in 11-transport) ──
  await prisma.ecommerceDeliveryRule.upsert({
    where:  { code: 'dar_es_salaam_default' },
    update: { isActive: true, ratePercent: RATES.standard.platformFee, priority: 10 },
    create: {
      code:        'dar_es_salaam_default',
      name:        'Dar es Salaam Delivery',
      description: '1.1% delivery fee (matches platform fee rate) on rounded selling price',
      region:      'dar_es_salaam',
      ruleType:    'percentage',
      ratePercent:  RATES.standard.platformFee,
      priority:    10,
      isDefault:   true,
      isActive:    true,
    },
  })

  await prisma.ecommerceDeliveryRule.upsert({
    where:  { code: 'free_delivery_100k' },
    update: { isActive: true },
    create: {
      code:          'free_delivery_100k',
      name:          'Free Delivery over 100k',
      description:   'Free delivery for orders above TZS 100,000',
      region:        'dar_es_salaam',
      ruleType:      'free',
      ratePercent:   0,
      minOrderValue: 100000,
      priority:      50,
      isDefault:     false,
      isActive:      true,
    },
  })
}
