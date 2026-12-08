/// Expense category ("Catégorie") available to the student.
class ExpenseCategory {
  const ExpenseCategory({
    required this.id,
    required this.name,
    required this.isPredefined,
    this.userId,
    this.sortOrder = 100,
  });

  final String id;
  final String name;
  final bool isPredefined;
  final String? userId;
  final int sortOrder;

  /// Default student categories available from first launch.
  static const List<ExpenseCategory> predefined = [
    ExpenseCategory(
      id: '00000000-0000-0000-0000-000000000001',
      name: 'Alimentation',
      isPredefined: true,
      sortOrder: 1,
    ),
    ExpenseCategory(
      id: '00000000-0000-0000-0000-000000000002',
      name: 'Transport',
      isPredefined: true,
      sortOrder: 2,
    ),
    ExpenseCategory(
      id: '00000000-0000-0000-0000-000000000003',
      name: 'Sorties',
      isPredefined: true,
      sortOrder: 3,
    ),
    ExpenseCategory(
      id: '00000000-0000-0000-0000-000000000004',
      name: 'Études',
      isPredefined: true,
      sortOrder: 4,
    ),
    ExpenseCategory(
      id: '00000000-0000-0000-0000-000000000005',
      name: 'Santé',
      isPredefined: true,
      sortOrder: 5,
    ),
    ExpenseCategory(
      id: '00000000-0000-0000-0000-000000000006',
      name: 'Autre',
      isPredefined: true,
      sortOrder: 6,
    ),
  ];
}
