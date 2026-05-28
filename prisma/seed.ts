/**
 * Central seeder — imports and runs each numbered seeder in order.
 *
 * Run with:  npm run seed
 *
 * Optional env flags:
 *   SEED_DEMO_CUSTOMERS=1       — include demo customer records (09)
 *   SEED_UPDATE_ADMIN_PASSWORD=1 — force-update admin password (03)
 */
import 'dotenv/config'
import { getPrisma, disconnectPrisma } from './utils/prisma'

import { seedCore }      from './seeders/01-core.seed'
import { seedAuth }      from './seeders/02-auth.seed'
import { seedUsers }     from './seeders/03-users.seed'
import { seedOrg }       from './seeders/04-org.seed'
import { seedCatalog }   from './seeders/05-catalog.seed'
import { seedPricing }   from './seeders/06-pricing.seed'
import { seedInventory } from '../prisma_old/07-inventory.seed'
import { seedDropship }  from '../prisma_old/08-dropship.seed'
import { seedCustomers } from './seeders/09-customers.seed'
import { seedFixes }     from './seeders/10-fixes.seed'
import { seedTransport }  from './seeders/11-transport.seed'
import { seedApprovals }  from './seeders/12-approvals.seed'

async function main() {
  const prisma = getPrisma()

  console.log('\n Starting Kemet seed...\n')

  await seedCore(prisma)       // status, gender, marital status, transaction types, country
  await seedAuth(prisma)       // permission groups, permissions, roles, Super Admin role-perms
  await seedUsers(prisma)      // admin employee from ADMIN_EMAIL / ADMIN_PASSWORD env vars
  await seedOrg(prisma)        // suppliers, stores, shops
  await seedCatalog(prisma)    // units, product categories (20)
  await seedPricing(prisma)    // pricing models, ecommerce rules, rounding, delivery, config
  await seedInventory(prisma)  // stocked products (Afiya, Mo, Kemet brand) + batches + opening stock
  // await seedDropship(prisma)   // Mo/MELT dropship catalogue → supplierProduct + virtual inventory
  await seedCustomers(prisma)  // demo customers (opt-in via SEED_DEMO_CUSTOMERS=1)
  await seedFixes(prisma)      // sequence resets + legacy category migrations
  await seedTransport(prisma)  // transport config, rules, delivery config, cutoff rule
  await seedApprovals(prisma)  // approval policies + levels per entity type

  console.log('\n Seed complete.\n')
}

main()
  .catch((e) => {
    console.error('Seed failed:', e)
    process.exit(1)
  })
  .finally(disconnectPrisma)
