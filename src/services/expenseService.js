const prisma = require('../config/prisma');

const getAllExpenses = async (userId, category) => {
  const where = { userId: parseInt(userId) };
  if (category) {
    where.category = category;
  }
  
  return await prisma.expense.findMany({
    where,
    orderBy: { createdAt: 'desc' },
  });
};

const createExpense = async (userId, data) => {
  return await prisma.expense.create({
    data: {
      amount: parseFloat(data.amount),
      category: data.category,
      description: data.description,
      userId: parseInt(userId),
    },
  });
};

const deleteExpense = async (userId, id) => {
  return await prisma.expense.delete({
    where: { 
      id: parseInt(id),
      userId: parseInt(userId) // Ensure user owns the expense before deleting
    },
  });
};

module.exports = {
  getAllExpenses,
  createExpense,
  deleteExpense,
};
