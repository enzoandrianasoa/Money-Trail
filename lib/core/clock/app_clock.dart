import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Abstraction over system time to allow deterministic testing of day/month transitions.
abstract class AppClock {
  const AppClock();

  DateTime now();
}

/// Production clock backed by [DateTime.now].
class SystemClock extends AppClock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}

final clockProvider = Provider<AppClock>((ref) => const SystemClock());
