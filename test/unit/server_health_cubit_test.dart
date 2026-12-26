import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_translator_test/core/network/server_health_cubit.dart';
import 'package:smart_translator_test/core/network/server_health_service.dart';

class _SequenceServerHealthService implements ServerHealthService {
  new(this.responses);

  final List<bool> responses;
  int requestCount = 0;

  @override
  Future<bool> isServerAlive({CancelToken? cancelToken}) async {
    requestCount++;
    return responses.isNotEmpty && responses.removeAt(0);
  }

  @override
  void dispose() {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('uses a 10-second interval between wake retries by default', () async {
    final service = _SequenceServerHealthService([true]);
    final cubit = ServerHealthCubit(service: service);

    try {
      expect(cubit.wakeRetryInterval, const Duration(seconds: 10));
    } finally {
      await cubit.close();
    }
  });

  test('keeps retrying a cold server until it responds healthy', () async {
    final service = _SequenceServerHealthService([false, true]);
    final cubit = ServerHealthCubit(
      service: service,
      wakeRetryInterval: const Duration(milliseconds: 1),
      wakeTimeout: const Duration(milliseconds: 100),
    );
    final awakeState = cubit.stream.firstWhere((state) => state is ServerAwake);

    try {
      expect(
        await awakeState.timeout(const Duration(seconds: 4)),
        isA<ServerAwake>(),
      );
      expect(service.requestCount, 2);
    } finally {
      await cubit.close();
    }
  });

  test(
    'stops retrying and marks the server asleep after the timeout',
    () async {
      final service = _SequenceServerHealthService([false]);
      final cubit = ServerHealthCubit(
        service: service,
        wakeRetryInterval: const Duration(milliseconds: 1),
        wakeTimeout: const Duration(milliseconds: 10),
      );
      final sleepingState = cubit.stream.firstWhere(
        (state) => state is ServerSleeping,
      );

      try {
        expect(
          await sleepingState.timeout(const Duration(seconds: 1)),
          isA<ServerSleeping>(),
        );
        expect(service.requestCount, greaterThan(1));
      } finally {
        await cubit.close();
      }
    },
  );
}
