import type { PrismaClient } from '@prisma/client'
import { hashPassword } from '../utils/hash'
import { getEnv, logStep } from '../utils/seed-helpers'

// ── Default seed users (one per role) ────────────────────────────────────────
// Passwords are overridden by env vars in production.
// All non-super-admin users get a generic default password that must be changed on first login.
const SEED_USERS: {
  empId:      string
  email:      string
  firstName:  string
  lastName:   string
  role:       string
  defaultPwd: string
  phone?:     string
}[] = [
  {
    empId:     'EMP-ADMIN',
    email:     '',           // filled from ADMIN_EMAIL env
    firstName: 'Super',
    lastName:  'Admin',
    role:      'Super Admin',
    defaultPwd: '',          // filled from ADMIN_PASSWORD env
  },
  {
    empId:     'EMP-MGR-001',
    email:     'manager@kemet.co.tz',
    firstName: 'Operations',
    lastName:  'Manager',
    role:      'Operations Manager',
    defaultPwd: 'Kemet@2025!',
  },
  {
    empId:     'EMP-SALES-001',
    email:     'sales@kemet.co.tz',
    firstName: 'Sales',
    lastName:  'Agent',
    role:      'Sales Agent',
    defaultPwd: 'Kemet@2025!',
  },
  {
    empId:     'EMP-INV-001',
    email:     'inventory@kemet.co.tz',
    firstName: 'Inventory',
    lastName:  'Clerk',
    role:      'Inventory Clerk',
    defaultPwd: 'Kemet@2025!',
  },
  {
    empId:     'EMP-FIN-001',
    email:     'finance@kemet.co.tz',
    firstName: 'Finance',
    lastName:  'Officer',
    role:      'Finance Officer',
    defaultPwd: 'Kemet@2025!',
  },
  {
    empId:     'EMP-PRO-001',
    email:     'procurement@kemet.co.tz',
    firstName: 'Procurement',
    lastName:  'Officer',
    role:      'Procurement Officer',
    defaultPwd: 'Kemet@2025!',
  },
  {
    empId:     'EMP-VIEW-001',
    email:     'viewer@kemet.co.tz',
    firstName: 'Report',
    lastName:  'Viewer',
    role:      'Viewer',
    defaultPwd: 'Kemet@2025!',
  },
]

export async function seedUsers(prisma: PrismaClient) {
  logStep('03 users')

  const env = getEnv()
  const shouldUpdatePassword = env.SEED_UPDATE_ADMIN_PASSWORD === '1'

  const [activeStatus, tz] = await Promise.all([
    prisma.status.findFirst({ where: { name: 'active' } }),
    prisma.country.findFirst({ where: { countryCode: 'TZ' } }),
  ])

  // Pre-load all roles into a map
  const allRoles = await prisma.role.findMany({ select: { roleId: true, description: true } })
  const roleMap  = new Map(allRoles.map((r) => [r.description, r.roleId]))

  for (const u of SEED_USERS) {
    const isSuperAdmin = u.role === 'Super Admin'

    // Super Admin email/password come from env; skip if not set
    const email    = isSuperAdmin ? (env.ADMIN_EMAIL || env.SEED_ADMIN_EMAIL || u.email) : u.email
    const password = isSuperAdmin ? (env.ADMIN_PASSWORD || env.SEED_ADMIN_PASSWORD || u.defaultPwd) : u.defaultPwd
    if (!email || !password) continue

    const roleId = roleMap.get(u.role) ?? null
    const passwordHash = await hashPassword(password)

    const existing = await prisma.employee.findUnique({ where: { email } })

    if (!existing) {
      await prisma.employee.create({
        data: {
          empId:     u.empId,
          email,
          password:  passwordHash,
          firstName: u.firstName,
          lastName:  u.lastName,
          phone:     isSuperAdmin ? (env.ADMIN_PHONE || null) : (u.phone ?? null),
          location:  isSuperAdmin ? (env.ADMIN_LOCATION || 'Dar es Salaam') : 'Dar es Salaam',
          statusId:  activeStatus?.statusId ?? 1,
          roleId,
          countryId: tz?.countryId ?? null,
        },
      })
    } else {
      // Always sync role; only update password if explicitly requested (Super Admin) or not yet set
      await prisma.employee.update({
        where: { userID: existing.userID },
        data: {
          empId:     existing.empId || u.empId,
          firstName: existing.firstName || u.firstName,
          lastName:  existing.lastName  || u.lastName,
          statusId:  existing.statusId  ?? (activeStatus?.statusId ?? 1),
          roleId:    roleId ?? existing.roleId,
          countryId: existing.countryId ?? (tz?.countryId ?? null),
          ...((isSuperAdmin && shouldUpdatePassword) ? { password: passwordHash } : {}),
        },
      })
    }
  }
}
