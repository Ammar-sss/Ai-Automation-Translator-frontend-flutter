import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';

/// Manages and persists practice streak days for the user.
@lazySingleton
class PracticeStreakService extends ChangeNotifier {
  new({required this.storage});

  final SecureStorageService storage;
  Set<String>? _cachedDates;

  @disposeMethod
  @override
  void dispose() => super.dispose();

  void reset() {
    _cachedDates = null;
    notifyListeners();
  }

  String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Loads practiced dates from storage into memory cache.
  Future<Set<String>> getPracticedDates() async {
    if (_cachedDates != null) return _cachedDates!;
    try {
      final raw = await storage.getPracticedDatesRaw();
      if (raw != null && raw.isNotEmpty) {
        _cachedDates = raw.split(',').where((s) => s.isNotEmpty).toSet();
      } else {
        _cachedDates = {};
      }
    } on Object catch (e, st) {
      AppLogger.warning(
        'PracticeStreakService.getPracticedDates failed',
        e,
        st,
      );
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
        await storage.savePracticedDatesRaw(dates.join(','));
      } on Object catch (e, st) {
        AppLogger.warning(
          'PracticeStreakService.recordPracticeToday failed',
          e,
          st,
        );
      }
    }
  }

  /// Checks if today is marked as practiced.
  bool isPracticedTodaySync() {
    if (_cachedDates == null) return false;
    return _cachedDates!.contains(_dateKey(DateTime.now()));
  }

  /// Returns the consecutive practice-day streak ending today or yesterday.
  Future<int> getCurrentStreakDays() async {
    final dates = await getPracticedDates();
    final today = DateTime.now();
    var day = DateTime(today.year, today.month, today.day);
    if (!dates.contains(_dateKey(day))) {
      day = day.subtract(const Duration(days: 1));
    }

    var streakDays = 0;
    while (dates.contains(_dateKey(day))) {
      streakDays++;
      day = day.subtract(const Duration(days: 1));
    }
    return streakDays;
  }

  /// Returns indices (0=Mon, 6=Sun) practiced in the current calendar week.
  Future<Set<int>> getPracticedWeekdaysForCurrentWeek() async {
    final dates = await getPracticedDates();
    return _weekdaysFrom(dates);
  }

  /// Synchronous helper for current week practiced weekdays (using cache if available).
  Set<int> getPracticedWeekdaysForCurrentWeekSync() {
    if (_cachedDates == null) return {};
    return _weekdaysFrom(_cachedDates!);
  }

  Set<int> _weekdaysFrom(Set<String> dates) {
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
