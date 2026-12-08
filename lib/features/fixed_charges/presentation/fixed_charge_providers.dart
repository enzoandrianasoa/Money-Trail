import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'package:gestiondepense/core/supabase/supabase_config.dart';
import 'package:gestiondepense/features/auth/presentation/auth_providers.dart';
import 'package:gestiondepense/features/budget/presentation/budget_providers.dart';
import 'package:gestiondepense/features/fixed_charges/data/supabase_fixed_charge_repository.dart';
import 'package:gestiondepense/features/fixed_charges/domain/fixed_charge.dart';
import 'package:gestiondepense/features/fixed_charges/domain/fixed_charge_repository.dart';

/// Provides the active [FixedChargeRepository] (overridden in tests with an in-memory fake).
final fixedChargeRepositoryProvider = Provider<FixedChargeRepository>((ref) {
  if (!SupabaseConfig.isConfigured) {
    throw StateError(
      'Supabase non configuré. Lance avec --dart-define=SUPABASE_URL=... '
      'et --dart-define=SUPABASE_ANON_KEY=...',
    );
  }
  return SupabaseFixedChargeRepository(sb.Supabase.instance.client);
});

/// Loads all fixed charges for the authenticated user.
final fixedChargesProvider = FutureProvider<List<FixedCharge>>(
  (ref) async {
    ref.watch(cycleRefreshProvider);
    final user = ref.watch(authStateProvider).value;
    if (user == null) return const [];

    final repo = ref.watch(fixedChargeRepositoryProvider);
    return repo.getFixedCharges(userId: user.id);
  },
  retry: (retryCount, error) => null,
);
