import 'package:flutter/foundation.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';

/// Manages and persists practice streak days for the user.
class PracticeStreakService extends ChangeNotifier {
  new _({SecureStorageService? storage})
    : _storage = storage ?? SecureStorageService();

  static final PracticeStreakService instance = PracticeStreakService._();

  final SecureStorageService _storage;
  Set<String>? _cachedDates;

  String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Loads practiced dates from storage into memory cache.
  Future<Set<String>> getPracticedDates() async {
    if (_cachedDates != null) return _cachedDates!;
    try {
      final raw = await _storage.getPracticedDatesRaw();
      if (raw != null && raw.isNotEmpty) {
        _cachedDates = raw.split(',').where((s) => s.isNotEmpty).toSet();
      } else {
        _cachedDates = {};
      }
    } catch (_) {
      _cachedDates = {};
    }
    notifyListeners();
    return _cachedDates!;
  }

  /// Records practice for today and notifies UI listeners.
  Future<void> recordPracticeToday() async {
    final dates = await getPracticedDates();
    final todayKey = _dateKey(DateTime.now());
    if (!dates.contains(todayKey)) {
      dates.add(todayKey);
      _cachedDates = dates;
      notifyListeners();
      try {
        await _storage.savePracticedDatesRaw(dates.join(','));
      } catch (_) {}
    }
  }

  /// Checks if today is marked as practiced.
  bool isPracticedTodaySync() {
    if (_cachedDates == null) return false;
    return _cachedDates!.contains(_dateKey(DateTime.now()));
  }

  /// Returns indices (0=Mon, 6=Sun) practiced in the current calendar week.
  Future<Set<int>> getPracticedWeekdaysForCurrentWeek() async {
    final dates = await getPracticedDates();
    final now = DateTime.now();
    final monday = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));

    final practicedWeekdays = <int>{};
    for (var i = 0; i < 7; i++) {
      final day = monday.add(Duration(days: i));
      if (dates.contains(_dateKey(day))) {
        practicedWeekdays.add(i);
      }
    }
    return practicedWeekdays;
  }

  /// Synchronous helper for current week practiced weekdays (using cache if available).
  Set<int> getPracticedWeekdaysForCurrentWeekSync() {
    if (_cachedDates == null) return {};
    final dates = _cachedDates!;
    final now = DateTime.now();
    final monday = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));

    final practicedWeekdays = <int>{};
    for (var i = 0; i < 7; i++) {
      final day = monday.add(Duration(days: i));
      if (dates.contains(_dateKey(day))) {
        practicedWeekdays.add(i);
      }
    }
    return practicedWeekdays;
  }
}
