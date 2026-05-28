const categoryService = require('../services/categoryService');

const getCategories = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const categories = await categoryService.getAllCategories(userId);
    res.json(categories);
  } catch (error) {
    next(error);
  }
};

const createCategory = async (req, res, next) => {
  try {
    const { name } = req.body;
    const userId = req.user.id;

    if (!name) {
      return res.status(400).json({ error: 'Category name is required' });
    }

    const category = await categoryService.createCategory(userId, { name });
    res.status(201).json(category);
  } catch (error) {
    if (error.code === 'P2002') {
      return res.status(400).json({ error: 'Category already exists for this user' });
    }
    next(error);
  }
};

const deleteCategory = async (req, res, next) => {
  try {
    const { id } = req.params;
    const userId = req.user.id;
    await categoryService.deleteCategory(userId, id);
    res.status(204).send();
  } catch (error) {
    if (error.code === 'P2025') {
      return res.status(404).json({ error: 'Category not found or unauthorized' });
    }
    next(error);
  }
};

module.exports = {
  getCategories,
  createCategory,
  deleteCategory,
};
