const test = require('node:test');
const assert = require('node:assert/strict');
const {
  calculateTotalExpenses,
  calculateCategoryTotal,
} = require('../services/expenseService');

test('calculateTotalExpenses sums all amounts correctly', () => {
  const expenses = [
    { amount: 100 },
    { amount: 200 },
    { amount: 300 },
  ];

  assert.equal(calculateTotalExpenses(expenses), 600);
});

test('calculateCategoryTotal sums by category correctly', () => {
  const expenses = [
    { category: 'Food', amount: 150 },
    { category: 'Food', amount: 75 },
    { category: 'Travel', amount: 200 },
  ];

  assert.equal(calculateCategoryTotal(expenses, 'Food'), 225);
});
