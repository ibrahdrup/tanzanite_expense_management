const expenseService = require('../services/expenseService');

const getExpenses = async (req, res, next) => {
  try {
    const { categoryId, categoryName } = req.query;
    const userId = req.user.id;
    const expenses = await expenseService.getAllExpenses(userId, { categoryId, categoryName });
    res.json(expenses);
  } catch (error) {
    next(error);
  }
};

const createExpense = async (req, res, next) => {
  try {
    const { amount, categoryId, description } = req.body;
    const userId = req.user.id;
    
    if (!amount || !categoryId) {
      return res.status(400).json({ error: 'Amount and categoryId are required' });
    }

    const expense = await expenseService.createExpense(userId, { amount, categoryId, description });
    res.status(201).json(expense);
  } catch (error) {
    next(error);
  }
};

const deleteExpense = async (req, res, next) => {
  try {
    const { id } = req.params;
    const userId = req.user.id;
    await expenseService.deleteExpense(userId, id);
    res.status(204).send();
  } catch (error) {
    if (error.code === 'P2025') {
      return res.status(404).json({ error: 'Expense not found or unauthorized' });
    }
    next(error);
  }
};

module.exports = {
  getExpenses,
  createExpense,
  deleteExpense,
};
