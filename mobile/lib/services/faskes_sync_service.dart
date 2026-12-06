import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../models/jkn_models.dart';

enum SyncConnectionState { disconnected, connecting, connected, error }

class SyncSnapshot {
  const SyncSnapshot({
    required this.version,
    required this.activeTicket,
    required this.referrals,
    required this.followUpSchedules,
    required this.visitHistory,
    this.lastEventMessage,
  });

  final int version;
  final QueueTicket? activeTicket;
  final List<ReferralRecord> referrals;
  final List<FollowUpSchedule> followUpSchedules;
  final List<VisitHistoryItem> visitHistory;
  final String? lastEventMessage;

  factory SyncSnapshot.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? ticketJson =
        json['activeTicket'] as Map<String, dynamic>?;
    return SyncSnapshot(
      version: (json['version'] as num?)?.toInt() ?? 0,
      activeTicket:
          ticketJson != null ? QueueTicket.fromJson(ticketJson) : null,
      referrals: (json['referrals'] as List<dynamic>?)
              ?.map((dynamic e) =>
                  ReferralRecord.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ReferralRecord>[],
      followUpSchedules: (json['followUpSchedules'] as List<dynamic>?)
              ?.map((dynamic e) =>
                  FollowUpSchedule.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <FollowUpSchedule>[],
      visitHistory: (json['visitHistory'] as List<dynamic>?)
              ?.map((dynamic e) =>
                  VisitHistoryItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <VisitHistoryItem>[],
      lastEventMessage: json['lastEventMessage'] as String?,
    );
  }
}

/// Real-time HTTP/SSE client bridging the Flutter patient app to the laptop's
/// Vite Faskes 1 & 2 Portal over USB (`http://127.0.0.1:5173`) or Wi-Fi LAN.
class FaskesSyncService {
  FaskesSyncService({this.enabledPlatformCalls = true});

  final bool enabledPlatformCalls;
  final ValueNotifier<SyncConnectionState> connectionStateNotifier =
      ValueNotifier<SyncConnectionState>(SyncConnectionState.disconnected);
  final ValueNotifier<String?> statusDetailNotifier =
      ValueNotifier<String?>(null);

  String _serverUrl = 'http://127.0.0.1:5173';
  bool _enabled = false;
  bool _isPaused = false;
  bool _disposed = false;
  int _lastVersion = -1;
  int _connectEpoch = 0;
  bool _isConnecting = false;
  DateTime? _lastSseActivityAt;
  HttpClient? _streamClient;
  StreamSubscription<String>? _sseSub;
  Timer? _reconnectTimer;
  Timer? _watchdogTimer;

  static const Duration _handshakeTimeout = Duration(seconds: 4);
  static const Duration _heartbeatStaleAfter = Duration(seconds: 22);
  static const Duration _resumeStaleAfter = Duration(seconds: 12);

  void Function(SyncSnapshot snapshot)? onSnapshotReceived;

  String get serverUrl => _serverUrl;
  bool get isEnabled => _enabled;
  bool get isPaused => _isPaused;
  SyncConnectionState get connectionState => connectionStateNotifier.value;

  String normalizeUrl(String raw) {
    String cleaned = raw.trim();
    if (cleaned.isEmpty) return 'http://127.0.0.1:5173';
    if (!cleaned.startsWith('http://') && !cleaned.startsWith('https://')) {
      cleaned = 'http://$cleaned';
    }
    while (cleaned.endsWith('/')) {
      cleaned = cleaned.substring(0, cleaned.length - 1);
    }
    return cleaned;
  }

  Future<void> configure({
    required String serverUrl,
    required bool enabled,
  }) async {
    final String normalized = normalizeUrl(serverUrl);
    final bool changed = normalized != _serverUrl || enabled != _enabled;
    _serverUrl = normalized;
    _enabled = enabled;
    if (!changed && enabled && connectionState == SyncConnectionState.connected) {
      return;
    }
    if (!enabled) {
      disconnect();
      return;
    }
    _isPaused = false;
    _ensureWatchdog();
    await connect();
  }

  void _ensureWatchdog() {
    if (_disposed || !enabledPlatformCalls || !_enabled || _isPaused) return;
    _watchdogTimer ??= Timer.periodic(const Duration(seconds: 8), (_) {
      if (_disposed || !_enabled || !enabledPlatformCalls) return;
      if (_isConnecting) return;
      if (connectionState != SyncConnectionState.connected) {
        unawaited(connect());
        return;
      }
      final DateTime? lastSeen = _lastSseActivityAt;
      if (lastSeen == null ||
          DateTime.now().difference(lastSeen) > _heartbeatStaleAfter) {
        unawaited(ensureAlive(forceRefresh: true));
      }
    });
  }

  Future<void> connect() async {
    if (_disposed || !enabledPlatformCalls || !_enabled || _isPaused) {
      debugPrint('[FaskesSync] skip connect disposed=$_disposed platform=$enabledPlatformCalls enabled=$_enabled paused=$_isPaused');
      return;
    }
    _ensureWatchdog();
    final int epoch = ++_connectEpoch;
    _isConnecting = true;
    _closeStreamOnly();
    connectionStateNotifier.value = SyncConnectionState.connecting;
    statusDetailNotifier.value = 'Menyambungkan ke $_serverUrl...';
    debugPrint('[FaskesSync] connecting to $_serverUrl/api/sync/events');

    try {
      final Uri uri = Uri.parse('$_serverUrl/api/sync/events');
      final HttpClient client = HttpClient()
        ..connectionTimeout = _handshakeTimeout
        ..findProxy = (Uri _) => 'DIRECT';
      _streamClient = client;

      final HttpClientRequest request =
          await client.getUrl(uri).timeout(_handshakeTimeout);
      if (epoch != _connectEpoch || _disposed || !_enabled) {
        client.close(force: true);
        return;
      }
      request.headers.set(HttpHeaders.acceptHeader, 'text/event-stream');
      request.headers.set(HttpHeaders.cacheControlHeader, 'no-cache');
      final HttpClientResponse response =
          await request.close().timeout(_handshakeTimeout);

      if (response.statusCode != 200) {
        throw HttpException('HTTP ${response.statusCode}', uri: uri);
      }

      if (epoch != _connectEpoch || _disposed || !_enabled) {
        client.close(force: true);
        return;
      }

      _lastSseActivityAt = DateTime.now();
      connectionStateNotifier.value = SyncConnectionState.connected;
      statusDetailNotifier.value = 'Terhubung real-time ke $_serverUrl';
      debugPrint('[FaskesSync] connected SSE stream');

      _sseSub = response
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen(
        _handleSseLine,
        onError: (Object err) {
          debugPrint('[FaskesSync] stream error: $err');
          if (epoch != _connectEpoch || _disposed || !_enabled) return;
          connectionStateNotifier.value = SyncConnectionState.error;
          statusDetailNotifier.value = 'Koneksi terputus, mencoba sambung ulang...';
          _scheduleReconnect();
        },
        onDone: () {
          debugPrint('[FaskesSync] stream done');
          if (epoch != _connectEpoch || _disposed || !_enabled) return;
          connectionStateNotifier.value = SyncConnectionState.error;
          statusDetailNotifier.value = 'Server belum aktif, mencoba sambung ulang...';
          _scheduleReconnect();
        },
        cancelOnError: true,
      );
    } catch (e) {
      debugPrint('[FaskesSync] connect error: $e');
      if (epoch != _connectEpoch || _disposed || !_enabled) return;
      _closeStreamOnly();
      connectionStateNotifier.value = SyncConnectionState.error;
      statusDetailNotifier.value =
          'Tidak dapat menghubungi $_serverUrl. Pastikan laptop menyala.';
      _scheduleReconnect();
    } finally {
      if (epoch == _connectEpoch) {
        _isConnecting = false;
      }
    }
  }

  void _handleSseLine(String line) {
    final String trimmed = line.trim();
    if (trimmed.isEmpty) return;
    _lastSseActivityAt = DateTime.now();
    if (!trimmed.startsWith('data:')) return;
    final String jsonText = trimmed.substring(5).trim();
    if (jsonText.isEmpty) return;
    try {
      final Object? decoded = jsonDecode(jsonText);
      if (decoded is! Map<String, dynamic>) return;
      final SyncSnapshot snapshot = SyncSnapshot.fromJson(decoded);
      if (snapshot.version == _lastVersion && snapshot.version > 0) return;
      _lastVersion = snapshot.version;
      onSnapshotReceived?.call(snapshot);
    } catch (_) {
      // Ignore malformed SSE payload.
    }
  }

  void _scheduleReconnect() {
    _reconnectTimer?.cancel();
    if (_disposed || !_enabled || _isPaused || !enabledPlatformCalls) return;
    _reconnectTimer = Timer(const Duration(seconds: 3), () {
      if (!_disposed && _enabled && !_isPaused) {
        unawaited(connect());
      }
    });
  }

  /// Pauses background SSE stream & watchdog timer when the app enters background
  /// so low-end elderly phones do not wake up CPU/network unnecessarily.
  void pauseForBackground() {
    if (_disposed || !_enabled || _isPaused) return;
    _isPaused = true;
    _isConnecting = false;
    _connectEpoch++;
    _watchdogTimer?.cancel();
    _watchdogTimer = null;
    _closeStreamOnly();
  }

  /// Resumes SSE stream & watchdog timer when the app returns to foreground.
  Future<void> resumeFromBackground() async {
    if (_disposed || !_enabled) return;
    _isPaused = false;
    _ensureWatchdog();
    await ensureAlive(forceRefresh: true);
  }

  /// Verifies an open SSE tunnel on app resume or stale heartbeat (recovers from OS socket freeze).
  Future<void> ensureAlive({bool forceRefresh = false}) async {
    if (_disposed || !enabledPlatformCalls || !_enabled || _isConnecting) return;
    final DateTime? lastSeen = _lastSseActivityAt;
    final bool sseStale = lastSeen == null ||
        DateTime.now().difference(lastSeen) > _resumeStaleAfter;
    if (connectionState != SyncConnectionState.connected ||
        forceRefresh ||
        sseStale) {
      await connect();
      return;
    }
    final HttpClient probe = HttpClient()
      ..connectionTimeout = const Duration(seconds: 2)
      ..findProxy = (Uri _) => 'DIRECT';
    try {
      final Uri uri = Uri.parse('$_serverUrl/api/sync/info');
      final HttpClientRequest req =
          await probe.getUrl(uri).timeout(const Duration(seconds: 2));
      final HttpClientResponse res =
          await req.close().timeout(const Duration(seconds: 2));
      final String body = await res.transform(utf8.decoder).join();
      if (res.statusCode != 200) {
        await connect();
        return;
      }
      final Object? decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final int serverVer = (decoded['version'] as num?)?.toInt() ?? -1;
        final int connectedClients =
            (decoded['connectedClients'] as num?)?.toInt() ?? 0;
        if (connectedClients <= 0 ||
            (serverVer >= 0 && serverVer != _lastVersion)) {
          await connect();
        }
      }
    } catch (_) {
      await connect();
    } finally {
      probe.close(force: true);
    }
  }

  Future<bool> sendAction(Map<String, dynamic> action) async {
    if (_disposed || !enabledPlatformCalls || !_enabled) return false;
    for (int attempt = 0; attempt < 2; attempt++) {
      final HttpClient client = HttpClient()
        ..connectionTimeout = _handshakeTimeout
        ..findProxy = (Uri _) => 'DIRECT';
      try {
        final Uri uri = Uri.parse('$_serverUrl/api/sync/action');
        final HttpClientRequest request =
            await client.postUrl(uri).timeout(_handshakeTimeout);
        request.headers.contentType = ContentType.json;
        request.write(jsonEncode(action));
        final HttpClientResponse response =
            await request.close().timeout(_handshakeTimeout);
        final String body = await response.transform(utf8.decoder).join();
        if (response.statusCode != 200) {
          debugPrint('[FaskesSync] action HTTP ${response.statusCode}: $body');
          if (attempt == 0) {
            await Future<void>.delayed(const Duration(milliseconds: 500));
            continue;
          }
          return false;
        }
        final Object? decoded = jsonDecode(body);
        if (decoded is Map<String, dynamic> &&
            decoded['state'] is Map<String, dynamic>) {
          final SyncSnapshot snapshot =
              SyncSnapshot.fromJson(decoded['state'] as Map<String, dynamic>);
          _lastVersion = snapshot.version;
          onSnapshotReceived?.call(snapshot);
        }
        final DateTime? lastSeen = _lastSseActivityAt;
        final bool sseStale = lastSeen == null ||
            DateTime.now().difference(lastSeen) > _resumeStaleAfter;
        if (connectionStateNotifier.value != SyncConnectionState.connected ||
            sseStale) {
          unawaited(connect());
        }
        return true;
      } catch (e) {
        debugPrint('[FaskesSync] action exception (attempt ${attempt + 1}): $e');
        if (attempt == 0 && !_disposed && _enabled) {
          await Future<void>.delayed(const Duration(milliseconds: 500));
          continue;
        }
        return false;
      } finally {
        client.close(force: true);
      }
    }
    return false;
  }

  void _closeStreamOnly() {
    _reconnectTimer?.cancel();
    unawaited(_sseSub?.cancel());
    _sseSub = null;
    _streamClient?.close(force: true);
    _streamClient = null;
  }

  void disconnect() {
    _enabled = false;
    _isPaused = false;
    _isConnecting = false;
    _connectEpoch++;
    _watchdogTimer?.cancel();
    _watchdogTimer = null;
    _closeStreamOnly();
    connectionStateNotifier.value = SyncConnectionState.disconnected;
    statusDetailNotifier.value = null;
  }

  void dispose() {
    _disposed = true;
    disconnect();
    connectionStateNotifier.dispose();
    statusDetailNotifier.dispose();
  }
}
