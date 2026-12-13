import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persisted record of a completed standalone Focus session.
class FocusSessionRecord {
  const FocusSessionRecord({
    required this.completedAt,
    required this.durationSeconds,
  });

  factory FocusSessionRecord.fromJson(Map<String, dynamic> json) {
    return FocusSessionRecord(
      completedAt: DateTime.parse(json['completed_at'] as String),
      durationSeconds: (json['duration_seconds'] as num).toInt(),
    );
  }

  final DateTime completedAt;
  final int durationSeconds;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'completed_at': completedAt.toUtc().toIso8601String(),
        'duration_seconds': durationSeconds,
      };
}

/// Local persistence for completed standalone Focus sessions.
@lazySingleton
class FocusSessionStore {
  FocusSessionStore();

  FocusSessionStore.withPrefs(SharedPreferences prefs) : _prefs = prefs;

  static const String storageKey = 'completed_focus_sessions_v1';
  SharedPreferences? _prefs;

  Future<SharedPreferences> _getPrefs() async =>
      _prefs ??= await SharedPreferences.getInstance();

  Future<List<FocusSessionRecord>> getSessions() async {
    final SharedPreferences prefs = await _getPrefs();
    final String? raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return const <FocusSessionRecord>[];
    try {
      final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(FocusSessionRecord.fromJson)
          .toList(growable: false);
    } catch (_) {
      return const <FocusSessionRecord>[];
    }
  }

  Future<void> recordSession({
    required DateTime completedAt,
    required int durationSeconds,
  }) async {
    if (durationSeconds <= 0) return;
    final SharedPreferences prefs = await _getPrefs();
    final List<FocusSessionRecord> existing = await getSessions();
    final List<FocusSessionRecord> updated = <FocusSessionRecord>[
      ...existing,
      FocusSessionRecord(
        completedAt: completedAt,
        durationSeconds: durationSeconds,
      ),
    ];
    await prefs.setString(
      storageKey,
      jsonEncode(updated.map((e) => e.toJson()).toList(growable: false)),
    );
  }
}
