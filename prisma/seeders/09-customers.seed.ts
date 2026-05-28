import type { PrismaClient } from '@prisma/client'
import { getEnv, logStep } from '../utils/seed-helpers'

// Demo customers — only seeded in dev/staging (SEED_DEMO_CUSTOMERS=1)
const DEMO_CUSTOMERS = [
  { firstName: 'Amina',  lastName: 'Hassan',  email: 'amina@example.com',  phone: '+255700000001' },
  { firstName: 'John',   lastName: 'Msembe',  email: 'john@example.com',   phone: '+255700000002' },
  { firstName: 'Fatuma', lastName: 'Ali',      email: 'fatuma@example.com', phone: '+255700000003' },
  { firstName: 'David',  lastName: 'Okonkwo', email: 'david@example.com',  phone: '+255700000004' },
  { firstName: 'Salma',  lastName: 'Juma',    email: 'salma@example.com',  phone: '+255700000005' },
]

export async function seedCustomers(prisma: PrismaClient) {
  logStep('09 customers')

  if (getEnv().SEED_DEMO_CUSTOMERS !== '1') {
    console.log('   Skipped (set SEED_DEMO_CUSTOMERS=1 to seed demo customers)')
    return
  }

  for (const c of DEMO_CUSTOMERS) {
    await prisma.customer.upsert({
      where:  { email: c.email },
      update: {},
      create: { firstName: c.firstName, lastName: c.lastName, email: c.email, phone: c.phone },
    })
  }
}
