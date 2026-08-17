const { pool } = require('../config/db');

const ALLOWED_CATEGORIES = ['Food', 'Travel', 'Shopping', 'Bills', 'Other'];

function calculateTotalExpenses(expenses) {
  return expenses.reduce((total, expense) => total + Number(expense.amount || 0), 0);
}

function calculateCategoryTotal(expenses, category) {
  return expenses
    .filter((expense) => expense.category === category)
    .reduce((total, expense) => total + Number(expense.amount || 0), 0);
}

function calculateCategorySummary(expenses) {
  return ALLOWED_CATEGORIES.reduce((summary, category) => {
    summary[category] = calculateCategoryTotal(expenses, category);
    return summary;
  }, {});
}

async function createExpense({ userId, amount, category, description, expenseDate }) {
  if (!userId) {
    throw new Error('User ID is required');
  }

  if (!amount || Number(amount) <= 0) {
    throw new Error('Invalid expense amount');
  }

  if (!ALLOWED_CATEGORIES.includes(category)) {
    throw new Error('Invalid category');
  }

  if (!expenseDate) {
    throw new Error('Expense date is required');
  }

  const [result] = await pool.execute(
    `INSERT INTO expenses (user_id, amount, category, description, expense_date)
     VALUES (?, ?, ?, ?, ?)`,
    [userId, Number(amount), category, description || '', new Date(expenseDate)]
  );

  return { id: result.insertId, userId, amount: Number(amount), category, description, expenseDate };
}

async function getExpensesByUser(userId, categoryFilter = null) {
  let query = 'SELECT * FROM expenses WHERE user_id = ?';
  const params = [userId];

  if (categoryFilter) {
    query += ' AND category = ?';
    params.push(categoryFilter);
  }

  query += ' ORDER BY expense_date DESC, created_at DESC';

  const [rows] = await pool.execute(query, params);
  return rows.map((row) => ({
    id: row.id,
    userId: row.user_id,
    amount: Number(row.amount),
    category: row.category,
    description: row.description,
    expenseDate: new Date(row.expense_date).toISOString().slice(0, 10),
    createdAt: row.created_at,
  }));
}

async function deleteExpense(userId, expenseId) {
  const [result] = await pool.execute(
    'DELETE FROM expenses WHERE id = ? AND user_id = ?',
    [expenseId, userId]
  );

  return result.affectedRows > 0;
}

async function getSummaryForUser(userId) {
  const expenses = await getExpensesByUser(userId);
  const total = calculateTotalExpenses(expenses);
  const byCategory = calculateCategorySummary(expenses);

  return {
    total,
    byCategory,
    count: expenses.length,
  };
}

module.exports = {
  ALLOWED_CATEGORIES,
  calculateTotalExpenses,
  calculateCategoryTotal,
  calculateCategorySummary,
  createExpense,
  getExpensesByUser,
  deleteExpense,
  getSummaryForUser,
};
