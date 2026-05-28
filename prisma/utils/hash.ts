import bcrypt from 'bcryptjs'

export async function hashPassword(plain: string): Promise<string> {
  const env = ((globalThis as any).process?.env ?? {}) as Record<string, string | undefined>
  const rounds = Number(env.BCRYPT_ROUNDS ?? 10)
  return await bcrypt.hash(plain, rounds)
}
