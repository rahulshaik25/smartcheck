const express = require('express');
const {
  createExpenseHandler,
  getExpensesHandler,
  deleteExpenseHandler,
  getSummaryHandler,
  analyzeSpendingHandler,
} = require('../controllers/expenseController');
const { requireAuth } = require('../middleware/auth');

const router = express.Router();

router.post('/expenses', requireAuth, createExpenseHandler);
router.get('/expenses', requireAuth, getExpensesHandler);
router.delete('/expenses/:id', requireAuth, deleteExpenseHandler);
router.get('/summary', requireAuth, getSummaryHandler);
router.post('/ai/analyze', requireAuth, analyzeSpendingHandler);

module.exports = router;
