import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_jkn_lansia/data/mock_patient_data.dart';
import 'package:mobile_jkn_lansia/models/jkn_models.dart';
import 'package:mobile_jkn_lansia/services/faskes_sync_service.dart';
import 'package:mobile_jkn_lansia/services/storage_service.dart';

void main() {
  test('FaskesSyncService connects SSE, recovers ensureAlive at same version, and retries sendAction', () async {
    final HttpServer server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    int sseConnections = 0;
    int connectedClientsMetric = 1;
    int actionAttempts = 0;
    final List<HttpResponse> openStreams = <HttpResponse>[];

    final StreamSubscription<HttpRequest> serverSub = server.listen((HttpRequest req) async {
      if (req.uri.path == '/api/sync/events') {
        sseConnections += 1;
        req.response.statusCode = HttpStatus.ok;
        req.response.headers.set('Content-Type', 'text/event-stream; charset=utf-8');
        req.response.bufferOutput = false;
        req.response.write(': keep-alive\n');
        req.response.write(
          'event: sync\ndata: ${jsonEncode(<String, dynamic>{
            'version': 12,
            'activeTicket': null,
            'referrals': const <dynamic>[],
            'followUpSchedules': const <dynamic>[],
            'visitHistory': const <dynamic>[],
            'lastEventMessage': 'Reset',
          })}\n\n',
        );
        await req.response.flush();
        openStreams.add(req.response);
        return;
      }

      if (req.uri.path == '/api/sync/info') {
        req.response.statusCode = HttpStatus.ok;
        req.response.headers.contentType = ContentType.json;
        req.response.write(
          jsonEncode(<String, dynamic>{
            'ok': true,
            'connectedClients': connectedClientsMetric,
            'version': 12,
          }),
        );
        await req.response.close();
        return;
      }

      if (req.uri.path == '/api/sync/action') {
        actionAttempts += 1;
        if (actionAttempts == 1) {
          req.response.statusCode = HttpStatus.serviceUnavailable;
          req.response.write('temporary');
          await req.response.close();
          return;
        }
        req.response.statusCode = HttpStatus.ok;
        req.response.headers.contentType = ContentType.json;
        req.response.write(
          jsonEncode(<String, dynamic>{
            'ok': true,
            'state': <String, dynamic>{
              'version': 13,
              'activeTicket': null,
              'referrals': const <dynamic>[],
              'followUpSchedules': const <dynamic>[],
              'visitHistory': const <dynamic>[],
              'lastEventMessage': 'Synced',
            },
          }),
        );
        await req.response.close();
        return;
      }

      req.response.statusCode = HttpStatus.notFound;
      await req.response.close();
    });

    final FaskesSyncService sync = FaskesSyncService(enabledPlatformCalls: true);
    final List<int> receivedVersions = <int>[];
    sync.onSnapshotReceived = (SyncSnapshot s) {
      receivedVersions.add(s.version);
    };

    try {
      await sync.configure(
        serverUrl: 'http://127.0.0.1:${server.port}',
        enabled: true,
      );
      await Future<void>.delayed(const Duration(milliseconds: 120));

      expect(sync.connectionState, SyncConnectionState.connected);
      expect(sseConnections, 1);
      expect(receivedVersions, <int>[12]);

      // Simulate silent drop on server while version remains 12.
      connectedClientsMetric = 0;
      await sync.ensureAlive();
      await Future<void>.delayed(const Duration(milliseconds: 120));

      expect(sseConnections, 2);
      expect(sync.connectionState, SyncConnectionState.connected);

      // sendAction should recover from transient first failure and retry cleanly.
      final bool sent = await sync.sendAction(<String, dynamic>{'type': 'sync:reset'});
      expect(sent, isTrue);
      expect(actionAttempts, 2);
      expect(receivedVersions.contains(13), isTrue);
    } finally {
      sync.dispose();
      for (final HttpResponse res in openStreams) {
        try {
          await res.close();
        } catch (_) {}
      }
      await serverSub.cancel();
      await server.close(force: true);
    }
  });

  test('FaskesSyncService pauses watchdog in background and resumes cleanly', () async {
    final FaskesSyncService sync = FaskesSyncService(enabledPlatformCalls: false);
    await sync.configure(serverUrl: 'http://127.0.0.1:5173', enabled: true);

    expect(sync.isEnabled, isTrue);
    expect(sync.isPaused, isFalse);

    sync.pauseForBackground();
    expect(sync.isEnabled, isTrue);
    expect(sync.isPaused, isTrue);

    await sync.resumeFromBackground();
    expect(sync.isEnabled, isTrue);
    expect(sync.isPaused, isFalse);

    sync.dispose();
  });

  test('StorageService caps visitHistory to 50 items and deduplicates identical saves', () async {
    final StorageService storage = StorageService.memory();
    final AccountState base = createDefaultAccountState();
    final List<VisitHistoryItem> manyVisits = List<VisitHistoryItem>.generate(
      65,
      (int i) => VisitHistoryItem(
        id: 'visit-$i',
        tanggal: '2026-01-${(i % 28) + 1}',
        namaFasilitas: 'Klinik Contoh',
        poli: 'Umum',
        dokter: 'dr. Andi',
        diagnosaRingkas: 'Kontrol rutin',
        resepObat: 'Amlodipine',
      ),
    );

    await storage.saveAccountState(base.copyWith(visitHistory: manyVisits));
    final AccountState reloaded = storage.loadAccountState();
    expect(reloaded.visitHistory.length, StorageService.maxStoredVisitHistory);
    expect(reloaded.visitHistory.first.id, 'visit-0');

    // Saving identical state again succeeds cleanly via deduplication cache.
    await storage.saveAccountState(reloaded);
    expect(storage.loadAccountState().visitHistory.length, StorageService.maxStoredVisitHistory);
  });
}
