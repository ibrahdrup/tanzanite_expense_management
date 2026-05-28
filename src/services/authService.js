const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const prisma = require('../config/prisma');

const register = async (userData) => {
  const hashedPassword = await bcrypt.hash(userData.password, 10);
  return prisma.user.create({
      data: {
          email: userData.email,
          password: hashedPassword,
          name: userData.name,
      },
      select: {id: true, email: true, name: true, createdAt: true},
  });
};

const login = async (email, password) => {
  const user = await prisma.user.findUnique({ where: { email } });
  if (!user) throw new Error('Invalid credentials');

  const isMatch = await bcrypt.compare(password, user.password);
  if (!isMatch) throw new Error('Invalid credentials');

  const token = jwt.sign(
    { userId: user.id },
    process.env.JWT_SECRET || 'fallback_secret',
    { expiresIn: process.env.JWT_EXPIRES_IN || '1d' }
  );

  return {
    user: { id: user.id, email: user.email, name: user.name },
    token,
  };
};

module.exports = { register, login };
