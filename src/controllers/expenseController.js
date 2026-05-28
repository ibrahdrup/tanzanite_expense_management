const expenseService = require('../services/expenseService');

const getExpenses = async (req, res, next) => {
  try {
    const { category } = req.query;
    const userId = req.user.id;
    const expenses = await expenseService.getAllExpenses(userId, category);
    res.json(expenses);
  } catch (error) {
    next(error);
  }
};

const createExpense = async (req, res, next) => {
  try {
    const { amount, category, description } = req.body;
    const userId = req.user.id;
    
    if (!amount || !category) {
      return res.status(400).json({ error: 'Amount and category are required' });
    }

    const expense = await expenseService.createExpense(userId, { amount, category, description });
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
