const prisma = require('../config/prisma');

const getAllCategories = async (userId) => {
  return await prisma.category.findMany({
    where: { userId: parseInt(userId) },
    orderBy: { name: 'asc' },
  });
};

const createCategory = async (userId, data) => {
  return await prisma.category.create({
    data: {
      name: data.name,
      userId: parseInt(userId),
    },
  });
};

const deleteCategory = async (userId, id) => {
  return await prisma.category.delete({
    where: {
      id: parseInt(id),
      userId: parseInt(userId),
    },
  });
};

module.exports = {
  getAllCategories,
  createCategory,
  deleteCategory,
};
