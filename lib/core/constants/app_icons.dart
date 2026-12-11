class AppIcons {
  AppIcons._();

  static const dashboard = 'assets/icons/ic_dashboard.svg';
  static const dashboardFilled = 'assets/icons/ic_dashboard_filled.svg';
  static const transaction = 'assets/icons/ic_transaction.svg';
  static const transactionFilled = 'assets/icons/ic_transaction_filled.svg';
  static const settings = 'assets/icons/ic_settings.svg';
  static const settingsFilled = 'assets/icons/ic_settings_filled.svg';
  static const income = 'assets/icons/ic_income.svg';
  static const expense = 'assets/icons/ic_expense.svg';
  static const category = 'assets/icons/ic_category.svg';
  static const categoryIcons = 'assets/icons/category/';
  static const customCategory = '${categoryIcons}custom_category.svg';
  static const import = 'assets/icons/ic_import.svg';
  static const logout = 'assets/icons/ic_logout.svg';
  static const profile = 'assets/icons/ic_profile.svg';
  static const emptyTransaction = 'assets/icons/ic_empty_transaction.svg';

  static String forCategoryId(String categoryId) {
    const defaultPrefix = 'default_';
    if (!categoryId.startsWith(defaultPrefix)) return customCategory;

    return '$categoryIcons$categoryId.svg';
  }
}
