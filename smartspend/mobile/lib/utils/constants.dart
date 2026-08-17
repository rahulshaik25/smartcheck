class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'SMARTSPEND_API_URL',
    defaultValue: 'http://localhost:3000',
  );

  static const List<String> expenseCategories = [
    'Food',
    'Travel',
    'Shopping',
    'Bills',
    'Other',
  ];
}
