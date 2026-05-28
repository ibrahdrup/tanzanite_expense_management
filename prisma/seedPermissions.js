/**
 * prisma/seedPermissions.js
 *
 * Seeds the canonical permission list into the database and creates
 * a "Super Admin" role that has every permission.
 *
 * Run with:
 *   node prisma/seedPermissions.js
 */
import prisma from "./client.js";

// ── Canonical permission list ─────────────────────────────────────────────────
// Keep in sync with admin_ecommerce_ref/components/layout/sidebar.tsx ALL_PERMISSIONS
const PERMISSIONS = [
  // Orders
  { name: "orders.view",        description: "View orders",                              group: "Orders" },
  { name: "orders.manage",      description: "Create and edit orders",                   group: "Orders" },
  // Products
  { name: "products.view",      description: "View products & categories",               group: "Products" },
  { name: "products.manage",    description: "Create and edit products",                 group: "Products" },
  // Inventory
  { name: "inventory.view",     description: "View inventory, units & batches",          group: "Inventory" },
  { name: "inventory.manage",   description: "Manage stock levels",                      group: "Inventory" },
  // Procurement
  { name: "procurement.view",   description: "View quotations, POs, invoices",           group: "Procurement" },
  { name: "procurement.manage", description: "Create procurement documents",             group: "Procurement" },
  // Pricing
  { name: "pricing.view",       description: "View pricing models",                      group: "Pricing" },
  { name: "pricing.manage",     description: "Create and edit pricing models",           group: "Pricing" },
  // Customers & Partners
  { name: "customers.view",     description: "View customers",                           group: "Relationships" },
  { name: "customers.manage",   description: "Edit customer accounts",                   group: "Relationships" },
  { name: "partners.view",      description: "View suppliers & manufacturers",           group: "Relationships" },
  { name: "partners.manage",    description: "Edit partner records",                     group: "Relationships" },
  // Finance
  { name: "finance.view",       description: "View finance, payments & reconciliation",  group: "Finance" },
  { name: "finance.manage",     description: "Process refunds and reconcile",            group: "Finance" },
  // Reports
  { name: "reports.view",       description: "View analytics & reports",                 group: "Analytics" },
  // Settings
  { name: "settings.view",      description: "Access Settings panel",                    group: "Admin" },
  { name: "settings.manage",    description: "Manage admin users & roles",               group: "Admin" },
  // Storefront
  { name: "storefront.manage",  description: "Edit storefront & website content",        group: "Admin" },
];

async function seed() {
  console.log("── Seeding permissions ──────────────────────────────────────");

  // 1. Find-or-create permission groups (name has no @unique constraint)
  const groupNames = [...new Set(PERMISSIONS.map((p) => p.group))];
  const groupMap = {};

  for (const name of groupNames) {
    let pg = await prisma.permissionGroup.findFirst({ where: { name } });
    if (!pg) {
      pg = await prisma.permissionGroup.create({ data: { name } });
      console.log(`  group created : ${name}`);
    } else {
      console.log(`  group exists  : ${name}`);
    }
    groupMap[name] = pg.permissionGroupId;
  }

  // 2. Upsert permissions (skip if already exists)
  const created = [];
  for (const p of PERMISSIONS) {
    const existing = await prisma.permission.findFirst({ where: { name: p.name } });
    if (existing) {
      console.log(`  exists : ${p.name}`);
    } else {
      await prisma.permission.create({
        data: {
          name: p.name,
          description: p.description,
          status: "active",
          permissionGroupId: groupMap[p.group] ?? null,
        },
      });
      created.push(p.name);
      console.log(`  created: ${p.name}`);
    }
  }

  console.log(`\n  ${created.length} new permission(s) created.\n`);

  // 3. Ensure "Super Admin" role exists
  let superAdmin = await prisma.role.findFirst({
    where: { description: "Super Admin" },
  });

  if (!superAdmin) {
    superAdmin = await prisma.role.create({ data: { description: "Super Admin" } });
    console.log("  role created : Super Admin");
  } else {
    console.log("  role exists  : Super Admin");
  }

  // 4. Assign every active permission to Super Admin (full replace)
  const allPerms = await prisma.permission.findMany({ where: { status: "active" } });
  await prisma.rolePermission.deleteMany({ where: { roleId: superAdmin.roleId } });
  await prisma.rolePermission.createMany({
    data: allPerms.map((p) => ({
      roleId:       superAdmin.roleId,
      permissionId: p.permissionId,
    })),
    skipDuplicates: true,
  });

  console.log(`  Super Admin now has ${allPerms.length} permission(s).`);
  console.log("\n── Done ─────────────────────────────────────────────────────");
}

seed()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(() => prisma.$disconnect());
