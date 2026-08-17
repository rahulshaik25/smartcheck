CREATE DATABASE IF NOT EXISTS smartspend CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE smartspend;

CREATE TABLE IF NOT EXISTS expenses (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id VARCHAR(255) NOT NULL,
  amount DECIMAL(10,2) NOT NULL,
  category ENUM('Food', 'Travel', 'Shopping', 'Bills', 'Other') NOT NULL,
  description VARCHAR(255) DEFAULT '',
  expense_date DATE NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_user_id (user_id),
  INDEX idx_expense_date (expense_date)
);

-- Optional example seed data for local testing:
-- INSERT INTO expenses (user_id, amount, category, description, expense_date)
-- VALUES
--   ('demo-user', 320.00, 'Food', 'Groceries', '2026-08-01'),
--   ('demo-user', 120.00, 'Travel', 'Metro card', '2026-08-05');
