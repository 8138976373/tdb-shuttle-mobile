import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/api/api.dart';

void main() {
  group('MockApi (lib/api)', () {
    test(
      'default config enforces 200-1500ms random latency on every call',
      () async {
        final api = MockApi(
          config: const MockNetworkConfig(failureRate: 0),
          random: Random(42),
        );

        expect(api.config.minDelayMs, 200);
        expect(api.config.maxDelayMs, 1500);

        final watch = Stopwatch()..start();
        final response = await api.ping();
        watch.stop();

        expect(response.latencyMs, inInclusiveRange(200, 1500));
        expect(watch.elapsedMilliseconds, greaterThanOrEqualTo(190));
        expect(response.data['status'], 'healthy');
      },
    );

    test(
      'keeps data in memory with deep-copy isolation across CRUD calls',
      () async {
        final api = MockApi(
          config: const MockNetworkConfig(
            maxDelayMs: 240,
            failureRate: 0,
          ),
          random: Random(7),
        );

        final created = await api.post<Map<String, dynamic>>(
          '/shuttles',
          body: <String, dynamic>{'name': 'Shuttle A', 'capacity': 24},
          parser: (raw) => Map<String, dynamic>.from(raw as Map),
        );

        expect(created.statusCode, 201);
        final id = created.data['id'] as String;

        // Mutate returned map locally and verify in-memory store is unaffected.
        created.data['name'] = 'TAMPERED';

        final fetched = await api.get<Map<String, dynamic>>(
          '/shuttles/$id',
          parser: (raw) => Map<String, dynamic>.from(raw as Map),
        );
        expect(fetched.data['name'], 'Shuttle A');

        final patched = await api.patch<Map<String, dynamic>>(
          '/shuttles/$id',
          body: <String, dynamic>{'capacity': 30},
          parser: (raw) => Map<String, dynamic>.from(raw as Map),
        );
        expect(patched.data['capacity'], 30);

        await api.delete<Map<String, dynamic>>(
          '/shuttles/$id',
          parser: (raw) => Map<String, dynamic>.from(raw as Map),
        );

        await expectLater(
          () => api.get<Map<String, dynamic>>(
            '/shuttles/$id',
            parser: (raw) => Map<String, dynamic>.from(raw as Map),
          ),
          throwsA(
            isA<MockApiException>().having(
              (e) => e.statusCode,
              'statusCode',
              404,
            ),
          ),
        );
      },
    );

    test(
      'simulates unreliable network transient errors and offline mode',
      () async {
        final unreliableApi = MockApi(
          config: const MockNetworkConfig(
            maxDelayMs: 220,
            failureRate: 1,
          ),
          random: Random(99),
        );

        await expectLater(
          unreliableApi.ping,
          throwsA(isA<MockApiException>()),
        );
        expect(unreliableApi.failedRequests, 1);

        final offlineApi = MockApi(
          config: const MockNetworkConfig(
            maxDelayMs: 210,
            failureRate: 0,
            isOffline: true,
          ),
        );

        await expectLater(
          offlineApi.ping,
          throwsA(
            isA<MockApiException>().having(
              (e) => e.kind,
              'kind',
              MockFailureKind.offline,
            ),
          ),
        );
      },
    );

    test('replays cached response for duplicate Idempotency-Key', () async {
      final api = MockApi(
        config: const MockNetworkConfig(
          maxDelayMs: 215,
          failureRate: 0,
        ),
      );

      final first = await api.post<Map<String, dynamic>>(
        '/bookings',
        headers: const <String, String>{'Idempotency-Key': 'idem-123'},
        body: const <String, dynamic>{'seat': 'A1'},
        parser: (raw) => Map<String, dynamic>.from(raw as Map),
      );

      final second = await api.post<Map<String, dynamic>>(
        '/bookings',
        headers: const <String, String>{'Idempotency-Key': 'idem-123'},
        body: const <String, dynamic>{'seat': 'A1'},
        parser: (raw) => Map<String, dynamic>.from(raw as Map),
      );

      expect(first.data['id'], second.data['id']);
      expect(second.meta['idempotentReplay'], isTrue);
      expect(api.store.count('bookings'), 1);
    });

    test('concurrent duplicate Idempotency-Key executes route once', () async {
      final api = MockApi(
        config: const MockNetworkConfig(
          minDelayMs: 0,
          maxDelayMs: 0,
          failureRate: 0,
        ),
      );
      var executions = 0;
      api.registerRoute(MockHttpMethod.post, '/slow-booking', (_) async {
        executions++;
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return <String, dynamic>{'id': 'booking-1'};
      });

      Future<MockApiResponse<Map<String, dynamic>>> submit() => api.post(
        '/slow-booking',
        headers: const <String, String>{'Idempotency-Key': 'same-attempt'},
        body: const <String, dynamic>{'tripId': 'trip-1'},
        parser: (raw) => Map<String, dynamic>.from(raw as Map),
      );

      final responses = await Future.wait(<Future<MockApiResponse<Map<String, dynamic>>>>[
        submit(),
        submit(),
      ]);

      expect(executions, 1);
      expect(responses[0].data['id'], 'booking-1');
      expect(responses[1].data['id'], 'booking-1');
      expect(
        responses.where((response) => response.meta['idempotentReplay'] == true),
        hasLength(1),
      );
    });
  });
}
