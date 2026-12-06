import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/mock_patient_data.dart';
import '../models/jkn_models.dart';

class StorageService {
  StorageService._(this._prefs);

  final SharedPreferences? _prefs;
  final Map<String, String> _memoryFallback = <String, String>{};
  final Map<String, String> _lastWrittenJson = <String, String>{};

  static const int maxStoredVisitHistory = 50;
  static const String _prefsKey = 'jkn_lansia_prefs_v3';
  static const String _ticketKey = 'jkn_lansia_ticket_v2';
  static const String _accountKey = 'jkn_lansia_account_v1';

  static Future<StorageService> create() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return StorageService._(prefs);
    } catch (_) {
      return StorageService._(null);
    }
  }

  /// Creates an in-memory fallback instance for deterministic testing.
  factory StorageService.memory() => StorageService._(null);

  String? _readString(String key) {
    final String? value = _prefs?.getString(key) ?? _memoryFallback[key];
    if (value != null && value.isNotEmpty) {
      _lastWrittenJson[key] = value;
    }
    return value;
  }

  Future<void> _writeString(String key, String value) async {
    if (_lastWrittenJson[key] == value) return;
    _lastWrittenJson[key] = value;
    _memoryFallback[key] = value;
    await _prefs?.setString(key, value);
  }

  Future<void> _removeKey(String key) async {
    _lastWrittenJson.remove(key);
    _memoryFallback.remove(key);
    await _prefs?.remove(key);
  }

  ElderPrefs loadElderPrefs() {
    final raw = _readString(_prefsKey);
    if (raw == null || raw.isEmpty) return const ElderPrefs();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return const ElderPrefs();
      return ElderPrefs.fromJson(decoded);
    } catch (_) {
      return const ElderPrefs();
    }
  }

  Future<void> saveElderPrefs(ElderPrefs prefs) async {
    try {
      await _writeString(_prefsKey, jsonEncode(prefs.toJson()));
    } catch (_) {
      // Ignore storage write errors so elderly UI never crashes.
    }
  }

  QueueTicket? loadActiveTicket() {
    final raw = _readString(_ticketKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return QueueTicket.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveActiveTicket(QueueTicket? ticket) async {
    try {
      if (ticket == null) {
        await _removeKey(_ticketKey);
        return;
      }
      await _writeString(_ticketKey, jsonEncode(ticket.toJson()));
    } catch (_) {
      // Ignore storage write errors.
    }
  }

  AccountState loadAccountState() {
    final raw = _readString(_accountKey);
    if (raw == null || raw.isEmpty) return createDefaultAccountState();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return createDefaultAccountState();
      final AccountState loaded = AccountState.fromJson(decoded);
      return loaded.copyWith(
        emergencyContacts: normalizeEmergencyContacts(loaded.emergencyContacts),
      );
    } catch (_) {
      return createDefaultAccountState();
    }
  }

  Future<void> saveAccountState(AccountState state) async {
    try {
      final AccountState boundedState =
          state.visitHistory.length > maxStoredVisitHistory
              ? state.copyWith(
                  visitHistory: state.visitHistory
                      .take(maxStoredVisitHistory)
                      .toList(growable: false),
                )
              : state;
      await _writeString(_accountKey, jsonEncode(boundedState.toJson()));
    } catch (_) {
      // Ignore storage write errors.
    }
  }
}
