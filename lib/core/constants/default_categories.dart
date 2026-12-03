const defaultExpenseCategories = <Map<String, Object>>[
  {
    'id': 'default_expense_food_drink',
    'name': 'Makanan & Minuman',
    'type': 'expense',
    'isDefault': true,
  },
  {
    'id': 'default_expense_transport',
    'name': 'Transportasi',
    'type': 'expense',
    'isDefault': true,
  },
  {
    'id': 'default_expense_shopping',
    'name': 'Belanja',
    'type': 'expense',
    'isDefault': true,
  },
  {
    'id': 'default_expense_bills',
    'name': 'Tagihan & Utilitas',
    'type': 'expense',
    'isDefault': true,
  },
  {
    'id': 'default_expense_savings',
    'name': 'Tabungan',
    'type': 'expense',
    'isDefault': true,
  },
  {
    'id': 'default_expense_health',
    'name': 'Kesehatan',
    'type': 'expense',
    'isDefault': true,
  },
  {
    'id': 'default_expense_entertainment',
    'name': 'Hiburan',
    'type': 'expense',
    'isDefault': true,
  },
  {
    'id': 'default_expense_education',
    'name': 'Pendidikan',
    'type': 'expense',
    'isDefault': true,
  },
  {
    'id': 'default_expense_other',
    'name': 'Lainnya',
    'type': 'expense',
    'isDefault': true,
  },
];

const defaultIncomeCategories = <Map<String, Object>>[
  {
    'id': 'default_income_salary',
    'name': 'Gaji',
    'type': 'income',
    'isDefault': true,
  },
  {
    'id': 'default_income_bonus',
    'name': 'Bonus',
    'type': 'income',
    'isDefault': true,
  },
  {
    'id': 'default_income_gift',
    'name': 'Hadiah',
    'type': 'income',
    'isDefault': true,
  },
  {
    'id': 'default_income_investment',
    'name': 'Investasi',
    'type': 'income',
    'isDefault': true,
  },
  {
    'id': 'default_income_other',
    'name': 'Lainnya',
    'type': 'income',
    'isDefault': true,
  },
];

const defaultCategories = [
  ...defaultExpenseCategories,
  ...defaultIncomeCategories,
];
