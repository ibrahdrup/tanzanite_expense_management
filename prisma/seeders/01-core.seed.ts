import type { PrismaClient } from '@prisma/client'
import { logStep, resetSerialSequence } from '../utils/seed-helpers'

export async function seedCore(prisma: PrismaClient) {
  logStep('01 core')

  await prisma.$transaction(async (tx) => {
    await Promise.all([
      tx.status.upsert({
        where: { statusId: 1 },
        update: { name: 'active' },
        create: { statusId: 1, name: 'active' },
      }),
      tx.status.upsert({
        where: { statusId: 2 },
        update: { name: 'inActive' },
        create: { statusId: 2, name: 'inActive' },
      }),
    ])

    await Promise.all([
      tx.gender.upsert({
        where: { genderId: 1 },
        update: { description: 'Male' },
        create: { genderId: 1, description: 'Male' },
      }),
      tx.gender.upsert({
        where: { genderId: 2 },
        update: { description: 'Female' },
        create: { genderId: 2, description: 'Female' },
      }),
      tx.gender.upsert({
        where: { genderId: 3 },
        update: { description: 'Other' },
        create: { genderId: 3, description: 'Other' },
      }),
    ])

    await Promise.all([
      tx.maritalStatus.upsert({
        where: { maritalStatusId: 1 },
        update: { description: 'Single' },
        create: { maritalStatusId: 1, description: 'Single' },
      }),
      tx.maritalStatus.upsert({
        where: { maritalStatusId: 2 },
        update: { description: 'Married' },
        create: { maritalStatusId: 2, description: 'Married' },
      }),
      tx.maritalStatus.upsert({
        where: { maritalStatusId: 3 },
        update: { description: 'Divorced' },
        create: { maritalStatusId: 3, description: 'Divorced' },
      }),
      tx.maritalStatus.upsert({
        where: { maritalStatusId: 4 },
        update: { description: 'Widowed' },
        create: { maritalStatusId: 4, description: 'Widowed' },
      }),
    ])

    await Promise.all([
      tx.transactionEndPoint.upsert({
        where: { endPointId: 1 },
        update: { description: 'Store' },
        create: { endPointId: 1, description: 'Store' },
      }),
      tx.transactionEndPoint.upsert({
        where: { endPointId: 2 },
        update: { description: 'Shop' },
        create: { endPointId: 2, description: 'Shop' },
      }),
      tx.transactionEndPoint.upsert({
        where: { endPointId: 3 },
        update: { description: 'System' },
        create: { endPointId: 3, description: 'System' },
      }),
    ])

    await Promise.all([
      tx.transactionType.upsert({
        where: { transactionTypeId: 1 },
        update: { name: 'Buy' },
        create: { transactionTypeId: 1, name: 'Buy' },
      }),
      tx.transactionType.upsert({
        where: { transactionTypeId: 2 },
        update: { name: 'Sell' },
        create: { transactionTypeId: 2, name: 'Sell' },
      }),
    ])

    const tz = await tx.country.findFirst({ where: { countryCode: 'TZ' } })
    if (!tz) {
      await tx.country.create({
        data: {
          countryName: 'Tanzania',
          countryCode: 'TZ',
          countryValue: 'TZ',
        },
      })
    } else {
      await tx.country.update({
        where: { countryId: tz.countryId },
        data: {
          countryName: tz.countryName || 'Tanzania',
          countryCode: tz.countryCode || 'TZ',
          countryValue: tz.countryValue || 'TZ',
        },
      })
    }
  })

  await resetSerialSequence(prisma, 'status', 'statusId')
  await resetSerialSequence(prisma, 'gender', 'genderId')
  await resetSerialSequence(prisma, 'marital_status', 'marital_status_id')
  await resetSerialSequence(prisma, 'TransactionEndPoint', 'endPointId')
  await resetSerialSequence(prisma, 'transaction_type', 'transactionTypeId')
}
