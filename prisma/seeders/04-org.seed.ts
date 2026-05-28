import type { PrismaClient } from '@prisma/client'
import { logStep } from '../utils/seed-helpers'

export async function seedOrg(prisma: PrismaClient) {
  logStep('04 org')

  const [activeStatus, storeEndpoint, shopEndpoint] = await Promise.all([
    prisma.status.findFirst({ where: { name: 'active' } }),
    prisma.transactionEndPoint.findFirst({ where: { description: 'Store' } }),
    prisma.transactionEndPoint.findFirst({ where: { description: 'Shop' } }),
  ])

  const statusId = activeStatus?.statusId ?? null

  await prisma.$transaction(async (tx) => {
    await Promise.all([
      tx.supplier.upsert({
        where: { supplierId: 1 },
        update: { name: 'Supplier 1', location: 'Tanzania', partnerType: 'supplier', statusId },
        create: { supplierId: 1, name: 'Supplier 1', location: 'Tanzania', partnerType: 'supplier', statusId },
      }),
      tx.supplier.upsert({
        where: { supplierId: 2 },
        update: { name: 'Default Supplier', location: 'Tanzania', partnerType: 'supplier', statusId },
        create: { supplierId: 2, name: 'Default Supplier', location: 'Tanzania', partnerType: 'supplier', statusId },
      }),
      tx.supplier.upsert({
        where: { supplierId: 3 },
        update: { name: 'Dropship Supplier - MELT', location: 'Tanzania', partnerType: 'supplier', statusId },
        create: { supplierId: 3, name: 'Dropship Supplier - MELT', location: 'Tanzania', partnerType: 'supplier', statusId },
      }),
    ])

    const stores = [
      { name: 'Store 1', location: 'Dar es Salaam' },
      { name: 'Kibaha', location: 'Coast' },
      { name: 'Temeke', location: 'Dar es Salaam' },
      { name: 'Virtual Dropship Store', location: 'Cloud' },
    ]
    for (const s of stores) {
      await tx.store.upsert({
        where: { name: s.name },
        update: { location: s.location, endPointId: storeEndpoint?.endPointId ?? null },
        create: { name: s.name, location: s.location, endPointId: storeEndpoint?.endPointId ?? null },
      })
    }

    await tx.shop.upsert({
      where: { shopId: 1 },
      update: {
        name: 'Main Shop',
        shopDescription: 'Default shop',
        statusId,
        endPointId: shopEndpoint?.endPointId ?? null,
      },
      create: {
        shopId: 1,
        name: 'Main Shop',
        shopDescription: 'Default shop',
        statusId,
        endPointId: shopEndpoint?.endPointId ?? null,
      },
    })
  })
}
