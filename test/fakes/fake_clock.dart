import 'package:gestiondepense/core/clock/app_clock.dart';

/// Controllable [AppClock] for testing day and month transitions.
class FakeClock extends AppClock {
  FakeClock(this._now);

  DateTime _now;

  void setNow(DateTime value) {
    _now = value;
  }

  void advanceDays(int days) {
    _now = _now.add(Duration(days: days));
  }

  @override
  DateTime now() => _now;
}
