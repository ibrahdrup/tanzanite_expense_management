import type { PrismaClient } from '@prisma/client'
import { logStep } from '../utils/seed-helpers'

// ── All permissions in the system ─────────────────────────────────────────────
const PERMISSIONS = [
  // Orders
  { name: 'orders.view',        description: 'View orders',                             group: 'Orders' },
  { name: 'orders.manage',      description: 'Create and edit orders',                  group: 'Orders' },
  // Products
  { name: 'products.view',      description: 'View products & categories',              group: 'Products' },
  { name: 'products.manage',    description: 'Create and edit products',                group: 'Products' },
  // Inventory
  { name: 'inventory.view',     description: 'View inventory, units & batches',         group: 'Inventory' },
  { name: 'inventory.manage',   description: 'Manage stock levels',                     group: 'Inventory' },
  // Procurement
  { name: 'procurement.view',   description: 'View quotations, POs, invoices',          group: 'Procurement' },
  { name: 'procurement.manage', description: 'Create procurement documents',            group: 'Procurement' },
  // Pricing
  { name: 'pricing.view',       description: 'View pricing models',                     group: 'Pricing' },
  { name: 'pricing.manage',     description: 'Create and edit pricing models',          group: 'Pricing' },
  // Customers & Partners
  { name: 'customers.view',     description: 'View customers',                          group: 'Relationships' },
  { name: 'customers.manage',   description: 'Edit customer accounts',                  group: 'Relationships' },
  { name: 'partners.view',      description: 'View suppliers & manufacturers',          group: 'Relationships' },
  { name: 'partners.manage',    description: 'Edit partner records',                    group: 'Relationships' },
  // Finance
  { name: 'finance.view',       description: 'View finance, payments & reconciliation', group: 'Finance' },
  { name: 'finance.manage',     description: 'Process refunds and reconcile',           group: 'Finance' },
  // Reports
  { name: 'reports.view',       description: 'View analytics & reports',                group: 'Analytics' },
  // Settings
  { name: 'settings.view',      description: 'Access Settings panel',                   group: 'Admin' },
  { name: 'settings.manage',    description: 'Manage admin users & roles',              group: 'Admin' },
  // Storefront
  { name: 'storefront.manage',  description: 'Edit storefront & website content',       group: 'Admin' },
]

// ── Role definitions ──────────────────────────────────────────────────────────
// Each role lists exactly the permissions it should have.
// Super Admin gets ALL permissions (resolved dynamically below).
const ROLES: { description: string; permissions: string[] }[] = [
  {
    description: 'Super Admin',
    permissions: ['*'],   // wildcard — all permissions granted
  },
  {
    // Full access except user/role management and storefront
    description: 'Admin',
    permissions: [
      'orders.view',      'orders.manage',
      'products.view',    'products.manage',
      'inventory.view',   'inventory.manage',
      'procurement.view', 'procurement.manage',
      'pricing.view',     'pricing.manage',
      'customers.view',   'customers.manage',
      'partners.view',    'partners.manage',
      'finance.view',     'finance.manage',
      'reports.view',
      'settings.view',
      'storefront.manage',
    ],
  },
  {
    // Operations: orders, inventory, procurement — no finance or settings
    description: 'Operations Manager',
    permissions: [
      'orders.view',      'orders.manage',
      'inventory.view',   'inventory.manage',
      'procurement.view', 'procurement.manage',
      'products.view',
      'customers.view',
      'partners.view',
      'reports.view',
    ],
  },
  {
    // Sales: orders and customers only
    description: 'Sales Agent',
    permissions: [
      'orders.view',    'orders.manage',
      'products.view',
      'customers.view', 'customers.manage',
      'inventory.view',
    ],
  },
  {
    // Warehouse / stock clerk: inventory only
    description: 'Inventory Clerk',
    permissions: [
      'inventory.view', 'inventory.manage',
      'products.view',
    ],
  },
  {
    // Finance team: finance + reports, no operational write access
    description: 'Finance Officer',
    permissions: [
      'finance.view',   'finance.manage',
      'orders.view',
      'procurement.view',
      'reports.view',
    ],
  },
  {
    // Procurement team: quotations, POs, invoices, suppliers
    description: 'Procurement Officer',
    permissions: [
      'procurement.view', 'procurement.manage',
      'partners.view',    'partners.manage',
      'inventory.view',
      'pricing.view',
    ],
  },
  {
    // Read-only across all operational modules
    description: 'Viewer',
    permissions: [
      'orders.view',
      'products.view',
      'inventory.view',
      'procurement.view',
      'pricing.view',
      'customers.view',
      'partners.view',
      'finance.view',
      'reports.view',
    ],
  },
]

export async function seedAuth(prisma: PrismaClient) {
  logStep('02 auth')

  // 1. Upsert permission groups
  const groupNames = [...new Set(PERMISSIONS.map((p) => p.group))]
  const groupMap = new Map<string, string>()

  for (const name of groupNames) {
    let group = await prisma.permissionGroup.findFirst({ where: { name } })
    if (!group) {
      group = await prisma.permissionGroup.create({ data: { name, status: 'active' } })
    } else if (group.status !== 'active') {
      await prisma.permissionGroup.update({
        where: { permissionGroupId: group.permissionGroupId },
        data:  { status: 'active' },
      })
    }
    groupMap.set(name, group.permissionGroupId)
  }

  // 2. Upsert permissions
  for (const p of PERMISSIONS) {
    const permissionGroupId = groupMap.get(p.group) ?? null
    const existing = await prisma.permission.findFirst({ where: { name: p.name, permissionGroupId } })
    if (!existing) {
      await prisma.permission.create({
        data: { name: p.name, description: p.description, status: 'active', permissionGroupId },
      })
    } else if (existing.status !== 'active' || existing.description !== p.description) {
      await prisma.permission.update({
        where: { permissionId: existing.permissionId },
        data:  { status: 'active', description: p.description },
      })
    }
  }

  // 3. Build a name → permissionId lookup
  const allPerms = await prisma.permission.findMany({
    where:  { status: 'active' },
    select: { permissionId: true, name: true },
  })
  const permMap = new Map(allPerms.map((p) => [p.name, p.permissionId]))

  // 4. Upsert roles and assign permissions
  for (const roleDef of ROLES) {
    let role = await prisma.role.findFirst({ where: { description: roleDef.description } })
    if (!role) {
      role = await prisma.role.create({ data: { description: roleDef.description } })
    }

    // Resolve which permissionIds this role gets
    const permIds: string[] =
      roleDef.permissions[0] === '*'
        ? allPerms.map((p) => p.permissionId)                          // Super Admin — all
        : roleDef.permissions.map((name) => permMap.get(name)).filter(Boolean) as string[]

    // Replace role's permissions cleanly
    await prisma.rolePermission.deleteMany({ where: { roleId: role.roleId } })
    if (permIds.length > 0) {
      await prisma.rolePermission.createMany({
        data: permIds.map((permissionId) => ({ roleId: role!.roleId, permissionId })),
        skipDuplicates: true,
      })
    }
  }
}
