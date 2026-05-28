/**
 * prisma/assignSuperAdmin.js
 *
 * Assigns the "Super Admin" role to an admin user by email.
 *
 * Usage:
 *   node prisma/assignSuperAdmin.js admin@example.com
 *
 * Or via npm script:
 *   npm run assign:superadmin -- admin@example.com
 */
import prisma from "./client.js";

const email = process.argv[2];

if (!email) {
  console.error("Usage: node prisma/assignSuperAdmin.js <email>");
  process.exit(1);
}

async function run() {
  // 1. Find Super Admin role
  const superAdmin = await prisma.role.findFirst({
    where: { description: "Super Admin" },
  });

  if (!superAdmin) {
    console.error("Super Admin role not found. Run: npm run seed:permissions first.");
    process.exit(1);
  }

  // 2. Find the employee
  const user = await prisma.employee.findUnique({ where: { email } });

  if (!user) {
    // List available users to help
    const users = await prisma.employee.findMany({
      select: { email: true, firstName: true, lastName: true },
      take: 10,
    });
    console.error(`No admin user found with email: ${email}`);
    console.error("Available users:");
    users.forEach((u) => console.error(`  ${u.email}  (${u.firstName ?? ""} ${u.lastName ?? ""})`));
    process.exit(1);
  }

  // 3. Assign role
  await prisma.employee.update({
    where: { userID: user.userID },
    data: { roleId: superAdmin.roleId },
  });

  console.log(`✓ Super Admin role assigned to ${email}`);
  console.log(`  Role ID : ${superAdmin.roleId}`);
  console.log(`  User ID : ${user.userID}`);
  console.log("\n  Log out and log back in so the new permissions take effect.");
}

run()
  .catch((e) => { console.error(e); process.exit(1); })
  .finally(() => prisma.$disconnect());
