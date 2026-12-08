import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:gestiondepense/app.dart';
import 'package:gestiondepense/features/auth/presentation/auth_providers.dart';

import 'fakes/in_memory_auth_repository.dart';

void main() {
  testWidgets('MoneyTrailApp renders AuthScreen when signed out', (tester) async {
    final authRepo = InMemoryAuthRepository();
    addTearDown(authRepo.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(authRepo)],
        child: const MoneyTrailApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Money Trail'), findsOneWidget);
  });
}
