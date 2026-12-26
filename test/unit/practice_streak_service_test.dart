import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/core/storage/practice_streak_service.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';

class MockSecureStorageService extends Mock implements SecureStorageService;

void main() {
  late MockSecureStorageService storage;
  late PracticeStreakService service;

  setUp(() {
    storage = MockSecureStorageService();
    when(() => storage.getPracticedDatesRaw()).thenAnswer((_) async => null);
    when(() => storage.savePracticedDatesRaw(any())).thenAnswer((_) async {});
    service = PracticeStreakService(storage: storage);
  });

  test('async and sync weekday lookups use the same current-week dates', () async {
    final today = DateTime.now();
    final monday = DateTime(
      today.year,
      today.month,
      today.day,
    ).subtract(Duration(days: today.weekday - 1));
    final expectedDays = <int>{0, 2, 6};
    final dates = expectedDays
        .map((weekday) {
          final day = monday.add(Duration(days: weekday));
          return '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
        })
        .join(',');
    when(() => storage.getPracticedDatesRaw()).thenAnswer((_) async => dates);

    final asyncWeekdays = await service.getPracticedWeekdaysForCurrentWeek();

    expect(asyncWeekdays, expectedDays);
    expect(service.getPracticedWeekdaysForCurrentWeekSync(), asyncWeekdays);
  });

  test('current streak counts consecutive dates through today', () async {
    final today = DateTime.now();
    final dates = List.generate(3, (offset) {
      final day = DateTime(
        today.year,
        today.month,
        today.day,
      ).subtract(Duration(days: offset));
      return '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    }).join(',');
    when(() => storage.getPracticedDatesRaw()).thenAnswer((_) async => dates);

    expect(await service.getCurrentStreakDays(), 3);
  });

  test('current streak stays active until the day after last practice', () async {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final date = DateTime(yesterday.year, yesterday.month, yesterday.day);
    final dateKey =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    when(() => storage.getPracticedDatesRaw()).thenAnswer((_) async => dateKey);

    expect(await service.getCurrentStreakDays(), 1);
  });

  test('storage read errors fall back to an empty date set', () async {
    when(() => storage.getPracticedDatesRaw())
        .thenAnswer((_) async => throw StateError('storage unavailable'));

    expect(await service.getPracticedDates(), isEmpty);
  });

  test('storage write errors are handled and keep today cached', () async {
    when(() => storage.savePracticedDatesRaw(any()))
        .thenAnswer((_) async => throw StateError('storage unavailable'));

    await service.recordPracticeToday();

    final today = DateTime.now();
    final todayKey =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    expect(await service.getPracticedDates(), contains(todayKey));
  });
}
