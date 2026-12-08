import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'package:gestiondepense/core/clock/app_clock.dart';
import 'package:gestiondepense/core/supabase/supabase_config.dart';
import 'package:gestiondepense/features/auth/presentation/auth_providers.dart';
import 'package:gestiondepense/features/budget/presentation/budget_providers.dart';
import 'package:gestiondepense/features/expenses/data/supabase_category_repository.dart';
import 'package:gestiondepense/features/expenses/data/supabase_expense_repository.dart';
import 'package:gestiondepense/features/expenses/domain/category_repository.dart';
import 'package:gestiondepense/features/expenses/domain/expense.dart';
import 'package:gestiondepense/features/expenses/domain/expense_category.dart';
import 'package:gestiondepense/features/expenses/domain/expense_repository.dart';

/// Provides the active [CategoryRepository] (overridden in tests with an in-memory fake).
final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  if (!SupabaseConfig.isConfigured) {
    throw StateError(
      'Supabase non configuré. Lance avec --dart-define=SUPABASE_URL=... '
      'et --dart-define=SUPABASE_ANON_KEY=...',
    );
  }
  return SupabaseCategoryRepository(sb.Supabase.instance.client);
});

/// Provides the active [ExpenseRepository] (overridden in tests with an in-memory fake).
final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  if (!SupabaseConfig.isConfigured) {
    throw StateError(
      'Supabase non configuré. Lance avec --dart-define=SUPABASE_URL=... '
      'et --dart-define=SUPABASE_ANON_KEY=...',
    );
  }
  return SupabaseExpenseRepository(sb.Supabase.instance.client);
});

/// Loads predefined and user-defined categories for the authenticated user.
final categoriesProvider = FutureProvider<List<ExpenseCategory>>(
  (ref) async {
    ref.watch(cycleRefreshProvider);
    final user = ref.watch(authStateProvider).value;
    if (user == null) return ExpenseCategory.predefined;

    final repo = ref.watch(categoryRepositoryProvider);
    return repo.getCategories(userId: user.id);
  },
  retry: (retryCount, error) => null,
);

/// Loads all expenses for the authenticated user and current calendar cycle.
final currentCycleExpensesAsyncProvider = FutureProvider<List<Expense>>(
  (ref) async {
    ref.watch(cycleRefreshProvider);
    final user = ref.watch(authStateProvider).value;
    if (user == null) return const [];

    final clock = ref.watch(clockProvider);
    final repo = ref.watch(expenseRepositoryProvider);
    return repo.getExpensesForCycle(
      userId: user.id,
      cycleDate: clock.now(),
    );
  },
  retry: (retryCount, error) => null,
);
