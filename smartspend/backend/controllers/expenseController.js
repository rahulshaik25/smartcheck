const {
  ALLOWED_CATEGORIES,
  createExpense,
  getExpensesByUser,
  deleteExpense,
  getSummaryForUser,
} = require('../services/expenseService');
const { analyzeSpending } = require('../services/aiService');
const { sendSuccess, sendError } = require('../utils/response');

async function createExpenseHandler(req, res) {
  try {
    const { amount, category, description, expenseDate } = req.body || {};

    if (!amount || Number(amount) <= 0) {
      return sendError(res, 'Invalid expense amount', 400);
    }

    if (!category || !ALLOWED_CATEGORIES.includes(category)) {
      return sendError(res, 'Category is required', 400);
    }

    if (!expenseDate) {
      return sendError(res, 'Expense date is required', 400);
    }

    const newExpense = await createExpense({
      userId: req.user.uid,
      amount,
      category,
      description: description || '',
      expenseDate,
    });

    return sendSuccess(res, newExpense, 201);
  } catch (error) {
    return sendError(res, error.message || 'Unable to create expense', 500);
  }
}

async function getExpensesHandler(req, res) {
  try {
    const { category } = req.query;
    const expenses = await getExpensesByUser(req.user.uid, category || null);
    return sendSuccess(res, expenses, 200);
  } catch (error) {
    return sendError(res, 'Unable to load expenses. Please try again.', 500);
  }
}

async function deleteExpenseHandler(req, res) {
  try {
    const deleted = await deleteExpense(req.user.uid, req.params.id);

    if (!deleted) {
      return sendError(res, 'Expense not found', 404);
    }

    return sendSuccess(res, { deleted: true }, 200);
  } catch (error) {
    return sendError(res, 'Unable to delete expense', 500);
  }
}

async function getSummaryHandler(req, res) {
  try {
    const summary = await getSummaryForUser(req.user.uid);
    return sendSuccess(res, summary, 200);
  } catch (error) {
    return sendError(res, 'Unable to load summary', 500);
  }
}

async function analyzeSpendingHandler(req, res) {
  try {
    const summary = await getSummaryForUser(req.user.uid);
    const result = await analyzeSpending(req.user.uid, summary);
    return sendSuccess(res, result, 200);
  } catch (error) {
    return sendError(res, 'Unable to analyze spending', 500);
  }
}

module.exports = {
  createExpenseHandler,
  getExpensesHandler,
  deleteExpenseHandler,
  getSummaryHandler,
  analyzeSpendingHandler,
};
