import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wsidappp/core/constants/supabase_tables.dart';
import 'package:wsidappp/features/planner/domain/entities/time_block.dart';
import 'package:wsidappp/features/planner/domain/repositories/planner_repository.dart';

/// Offline-first repository for Daily Planner time blocks (`public.time_blocks`
/// when online/available, backed by `SharedPreferences` JSON cache).
@LazySingleton(as: PlannerRepository)
class PlannerRepositoryImpl implements PlannerRepository {
  PlannerRepositoryImpl(this._supabase, this._prefs);

  final SupabaseClient _supabase;
  final SharedPreferences _prefs;

  static const String _blocksKeyPrefix = 'planner_time_blocks_v1_';
  static const String _windDownKey = 'planner_wind_down_minute_v1';

  @override
  String get currentUserIdOrLocal =>
      _supabase.auth.currentUser?.id ?? 'local_user';

  String _cacheKey(DateTime date) =>
      '$_blocksKeyPrefix${TimeBlock.formatDateOnly(date)}';

  List<TimeBlock> _readLocal(DateTime date) {
    final String? raw = _prefs.getString(_cacheKey(date));
    if (raw == null || raw.isEmpty) return const <TimeBlock>[];
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is List<dynamic>) {
        final List<TimeBlock> blocks = decoded
            .whereType<Map<String, dynamic>>()
            .map(TimeBlock.fromJson)
            .toList(growable: true);
        blocks.sort((a, b) => a.startMinute.compareTo(b.startMinute));
        return blocks;
      }
    } catch (_) {}
    return const <TimeBlock>[];
  }

  Future<void> _writeLocal(DateTime date, List<TimeBlock> blocks) async {
    final List<TimeBlock> sorted = List<TimeBlock>.from(blocks)
      ..sort((a, b) => a.startMinute.compareTo(b.startMinute));
    await _prefs.setString(
      _cacheKey(date),
      jsonEncode(sorted.map((TimeBlock b) => b.toJson()).toList()),
    );
  }

  @override
  Future<List<TimeBlock>> fetchBlocksForDate(DateTime date) async {
    final DateTime normalized = TimeBlock.normalizeDay(date);
    final User? user = _supabase.auth.currentUser;
    if (user != null) {
      try {
        final List<dynamic> rows = await _supabase
            .from(SupabaseTables.timeBlocks)
            .select()
            .eq('user_id', user.id)
            .eq('block_date', TimeBlock.formatDateOnly(normalized))
            .order('start_minute', ascending: true);

        final List<TimeBlock> remote = rows
            .map((dynamic r) => TimeBlock.fromJson(r as Map<String, dynamic>))
            .toList(growable: false);
        await _writeLocal(normalized, remote);
        return remote;
      } catch (e) {
        if (kDebugMode) {
          debugPrint('PlannerRepositoryImpl.fetchBlocksForDate local fallback: $e');
        }
      }
    }
    return _readLocal(normalized);
  }

  @override
  Future<TimeBlock> saveBlock(TimeBlock block) async {
    final DateTime normalized = TimeBlock.normalizeDay(block.blockDate);
    final User? user = _supabase.auth.currentUser;
    final TimeBlock target = block.copyWith(
      blockDate: normalized,
      userId: user?.id ?? block.userId,
    );

    final List<TimeBlock> local = List<TimeBlock>.from(_readLocal(normalized));
    final int existingIdx = local.indexWhere((TimeBlock b) => b.id == target.id);
    if (existingIdx >= 0) {
      local[existingIdx] = target;
    } else {
      local.add(target);
    }
    await _writeLocal(normalized, local);

    if (user != null) {
      try {
        final Map<String, dynamic>? row = await _supabase
            .from(SupabaseTables.timeBlocks)
            .upsert(target.toJson(), onConflict: 'id')
            .select()
            .maybeSingle();
        if (row != null) {
          final TimeBlock synced = TimeBlock.fromJson(row);
          final int idx = local.indexWhere((TimeBlock b) => b.id == synced.id);
          if (idx >= 0) {
            local[idx] = synced;
            await _writeLocal(normalized, local);
          }
          return synced;
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint('PlannerRepositoryImpl.saveBlock local fallback: $e');
        }
      }
    }
    return target;
  }

  @override
  Future<void> deleteBlock(String id, DateTime date) async {
    final DateTime normalized = TimeBlock.normalizeDay(date);
    final List<TimeBlock> remaining = _readLocal(normalized)
        .where((TimeBlock b) => b.id != id)
        .toList(growable: false);
    await _writeLocal(normalized, remaining);

    final User? user = _supabase.auth.currentUser;
    if (user != null) {
      try {
        await _supabase
            .from(SupabaseTables.timeBlocks)
            .delete()
            .eq('id', id)
            .eq('user_id', user.id);
      } catch (e) {
        if (kDebugMode) {
          debugPrint('PlannerRepositoryImpl.deleteBlock local fallback: $e');
        }
      }
    }
  }

  @override
  int getWindDownMinute() {
    return (_prefs.getInt(_windDownKey) ?? TimeBlock.defaultWindDownMinute)
        .clamp(TimeBlock.timelineStartMinute + 60, TimeBlock.timelineEndMinute);
  }

  @override
  Future<void> setWindDownMinute(int minute) async {
    final int clamped = minute.clamp(
      TimeBlock.timelineStartMinute + 60,
      TimeBlock.timelineEndMinute,
    );
    await _prefs.setInt(_windDownKey, clamped);
  }
}
