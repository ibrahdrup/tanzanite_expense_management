import 'dotenv/config'
import { PrismaClient } from '@prisma/client'
import { PrismaPg } from '@prisma/adapter-pg'

let prismaSingleton: PrismaClient | null = null

export function getPrisma(): PrismaClient {
  if (!prismaSingleton) {
    const env = ((globalThis as any).process?.env ?? {}) as Record<string, string | undefined>
    const adapter = new PrismaPg({ connectionString: env.DATABASE_URL! })
    prismaSingleton = new PrismaClient({ adapter })
  }
  return prismaSingleton
}

export async function disconnectPrisma() {
  if (prismaSingleton) {
    await prismaSingleton.$disconnect()
    prismaSingleton = null
  }
}
