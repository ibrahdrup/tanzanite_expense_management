import type { PrismaClient } from '@prisma/client'
import { DeliveryMode } from '@prisma/client'
import { logStep } from '../utils/seed-helpers'

export async function seedTransport(prisma: PrismaClient) {
  logStep('11 transport')

  // ── TransportConfig: default Kemet internal delivery rate card ─────────────
  await prisma.transportConfig.upsert({
    where:  { name: 'default' },
    update: {},
    create: {
      name:          'default',
      description:   'Default Kemet internal transport rate — Dar es Salaam & environs',
      isActive:      true,
      isDefault:     true,
      baseRate:      3000,      // TZS flat base before per-km/kg adjustments
      perKmRate:     300,       // TZS per km
      perKgRate:     150,       // TZS per kg
      minimumCharge: 3000,      // floor — never charge less than base
      appliesTo:     'kemet_delivery',
      region:        'Dar es Salaam',
      // Distance bands — flat rate per zone regardless of km calculation
      distanceBands: [
        { label: 'CBD / Ilala',          maxKm: 5,  rate: 3000 },
        { label: 'Inner suburbs',        maxKm: 15, rate: 5000 },
        { label: 'Outer suburbs',        maxKm: 30, rate: 8000 },
        { label: 'Peri-urban / Coast',   maxKm: 60, rate: 12000 },
      ],
      // Weight surcharge bands (applied on top of distance rate)
      weightBands: [
        { label: 'Light',    maxKg: 5,  surcharge: 0 },
        { label: 'Medium',   maxKg: 20, surcharge: 1000 },
        { label: 'Heavy',    maxKg: 50, surcharge: 3000 },
        { label: 'Bulk',     maxKg: null, surcharge: 6000 },
      ],
    },
  })

  // ── TransportRules: per-zone flat rates aligned with distance bands ─────────
  const transportRules = [
    {
      name:      'Local — CBD / Ilala',
      zone:      'local',
      baseRate:  3000,
      minWeight: 0,
      maxWeight: 50,
      priority:  10,
    },
    {
      name:      'Local — Inner Suburbs',
      zone:      'local',
      baseRate:  5000,
      minWeight: 0,
      maxWeight: 50,
      priority:  9,
    },
    {
      name:      'Regional — Outer Suburbs',
      zone:      'regional',
      baseRate:  8000,
      minWeight: 0,
      maxWeight: 100,
      priority:  8,
    },
    {
      name:      'Regional — Peri-urban / Coast',
      zone:      'regional',
      baseRate:  12000,
      minWeight: 0,
      maxWeight: 200,
      priority:  7,
    },
    {
      name:      'Long Distance — Upcountry',
      zone:      'long_distance',
      baseRate:  25000,
      minWeight: 0,
      maxWeight: null,
      priority:  5,
    },
  ]

  for (const rule of transportRules) {
    const existing = await prisma.transportRule.findFirst({ where: { name: rule.name } })
    if (existing) {
      await prisma.transportRule.update({
        where: { id: existing.id },
        data:  { zone: rule.zone, baseRate: rule.baseRate, minWeight: rule.minWeight, maxWeight: rule.maxWeight ?? null, isActive: true, priority: rule.priority },
      })
    } else {
      await prisma.transportRule.create({
        data: {
          name:      rule.name,
          zone:      rule.zone,
          baseRate:  rule.baseRate,
          minWeight: rule.minWeight,
          maxWeight: rule.maxWeight ?? null,
          isActive:  true,
          priority:  rule.priority,
        },
      })
    }
  }

  // ── DeliveryCutoffRule: order-by cutoff for same-day / next-day slotting ───
  const cutoffData = {
    name:                   'Standard Cutoff',
    cutoffTime:             '12:00',
    beforeCutoffOffsetDays: 1,
    afterCutoffOffsetDays:  2,
    appliesToSources:       ['all'],
    isActive:               true,
  }
  const existingCutoff = await prisma.deliveryCutoffRule.findFirst({ where: { name: 'Standard Cutoff' } })
  if (existingCutoff) {
    await prisma.deliveryCutoffRule.update({ where: { id: existingCutoff.id }, data: cutoffData })
  } else {
    await prisma.deliveryCutoffRule.create({ data: cutoffData })
  }

  // ── DeliveryConfig: default config for Dar es Salaam ───────────────────────
  await prisma.deliveryConfig.upsert({
    where:  { name: 'default' },
    update: {},
    create: {
      name:                'default',
      description:         'Default Dar es Salaam delivery configuration',
      isActive:            true,
      isDefault:           true,
      allowedModes:        [
        DeliveryMode.kemet_delivery,
        DeliveryMode.supplier_delivery,
        DeliveryMode.pickup,
      ],
      defaultMode:             DeliveryMode.kemet_delivery,
      cutoffTime:              '12:00',
      operatingDays:           ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday'],
      maxDailyDeliveries:      null,   // unlimited
      deliveryLeadTimeDays:    1,
      standardDeliveryDays:    3,
      expressDeliveryDays:     1,
      expressAvailable:        false,
      expressSurcharge:        null,
      region:                  'Dar es Salaam',
    },
  })
}
