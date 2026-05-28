const prisma = require('../config/prisma');

const getAllExpenses = async (userId, { categoryId, categoryName }) => {
  const where = { userId: parseInt(userId) };

  // Filter by ID if provided
  if (categoryId) {
    where.categoryId = parseInt(categoryId);
  } 
  // Alternatively, filter by Name (partial match) if provided
  else if (categoryName) {
    where.category = {
      name: {
        contains: categoryName
      },
    };
  }

  return prisma.expense.findMany({
      where,
      include: {
          category: true,
      },
      orderBy: {createdAt: 'desc'},
  });
};

const createExpense = async (userId, data) => {
  return prisma.expense.create({
      data: {
          amount: parseFloat(data.amount),
          description: data.description,
          categoryId: parseInt(data.categoryId),
          userId: parseInt(userId),
      },
      include: {
          category: true,
      },
  });
};

const deleteExpense = async (userId, id) => {
  return prisma.expense.delete({
      where: {
          id: parseInt(id),
          userId: parseInt(userId),
      },
  });
};

module.exports = {
  getAllExpenses,
  createExpense,
  deleteExpense,
};
