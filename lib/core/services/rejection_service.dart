import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/rejection_record.dart';
import 'penalty_service.dart';

/// 거절 기록 관리 서비스
/// 거절 히스토리 추적 및 페널티 시스템 연동
class RejectionService {
  static final RejectionService _instance = RejectionService._internal();
  factory RejectionService() => _instance;
  RejectionService._internal();

  static const String _keyPrefix = 'rejection_records_';
  static const int _maxHistorySize = 100; // 최대 저장 히스토리 개수

  final PenaltyService _penaltyService = PenaltyService();

  /// 거절 기록하기
  /// 거절을 기록하고 페널티 카운터를 증가시킵니다.
  ///
  /// Returns: (record, updatedPenalty, isRestricted)
  Future<(RejectionRecord, bool)> recordRejection({
    required String userId,
    required String matchId,
    String? reason,
    String? targetId,
    String? targetName,
  }) async {
    // 1. 거절 가능 여부 확인
    final canReject = await _penaltyService.canReject(userId);
    if (!canReject) {
      throw RejectionException('거절 횟수를 초과했습니다. 24시간 후 다시 시도해주세요.');
    }

    // 2. 거절 기록 생성
    final record = RejectionRecord.create(
      userId: userId,
      matchId: matchId,
      reason: reason,
      targetId: targetId,
      targetName: targetName,
    );

    // 3. 히스토리에 저장
    await _addToHistory(record);

    // 4. 페널티 카운터 증가
    final updatedPenalty = await _penaltyService.incrementRejectionCount(userId);

    // 5. 제한 상태 확인 (5회 도달 시 페널티 적용)
    final bool isRestricted = updatedPenalty.isRestricted;
    if (isRestricted) {
      await _penaltyService.applyPenalty(userId);
    }

    return (record, isRestricted);
  }

  /// 사용자의 거절 히스토리 가져오기
  Future<List<RejectionRecord>> getRejectionHistory(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_keyPrefix$userId';
    final jsonString = prefs.getString(key);

    if (jsonString == null) {
      return [];
    }

    try {
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList
          .map((json) => RejectionRecord.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      // 파싱 오류 시 빈 리스트 반환
      return [];
    }
  }

  /// 최근 거절 기록 N개 가져오기
  Future<List<RejectionRecord>> getRecentRejections(
    String userId, {
    int limit = 10,
  }) async {
    final history = await getRejectionHistory(userId);
    if (history.isEmpty) return [];

    // 최신순 정렬
    history.sort((a, b) => b.rejectedAt.compareTo(a.rejectedAt));
    return history.take(limit).toList();
  }

  /// 특정 기간 내 거절 횟수 가져오기
  Future<int> getRejectionCountInPeriod(
    String userId, {
    required Duration period,
  }) async {
    final history = await getRejectionHistory(userId);
    if (history.isEmpty) return 0;

    final cutoffTime = DateTime.now().subtract(period);
    return history.where((record) => record.rejectedAt.isAfter(cutoffTime)).length;
  }

  /// 오늘의 거절 횟수
  Future<int> getTodayRejectionCount(String userId) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final history = await getRejectionHistory(userId);

    return history.where((record) => record.rejectedAt.isAfter(today)).length;
  }

  /// 거절 사유 통계
  Future<Map<String, int>> getRejectionReasonStats(String userId) async {
    final history = await getRejectionHistory(userId);
    final stats = <String, int>{};

    for (final record in history) {
      if (record.reason != null) {
        stats[record.reason!] = (stats[record.reason!] ?? 0) + 1;
      }
    }

    return stats;
  }

  /// 거절 히스토리에 추가
  Future<void> _addToHistory(RejectionRecord record) async {
    final history = await getRejectionHistory(record.userId);

    // 새 기록 추가
    history.add(record);

    // 최대 크기 초과 시 오래된 기록 제거
    if (history.length > _maxHistorySize) {
      history.sort((a, b) => b.rejectedAt.compareTo(a.rejectedAt));
      history.removeRange(_maxHistorySize, history.length);
    }

    // 저장
    await _saveHistory(record.userId, history);
  }

  /// 거절 히스토리 저장
  Future<void> _saveHistory(String userId, List<RejectionRecord> history) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_keyPrefix$userId';
    final jsonList = history.map((record) => record.toJson()).toList();
    final jsonString = jsonEncode(jsonList);
    await prefs.setString(key, jsonString);
  }

  /// 특정 거절 기록 삭제
  Future<void> deleteRejection(String userId, String recordId) async {
    final history = await getRejectionHistory(userId);
    history.removeWhere((record) => record.id == recordId);
    await _saveHistory(userId, history);
  }

  /// 거절 히스토리 전체 삭제 (테스트용)
  Future<void> clearRejectionHistory(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_keyPrefix$userId';
    await prefs.remove(key);
  }

  /// 모든 사용자의 거절 히스토리 삭제 (개발/테스트용)
  Future<void> clearAllRejectionHistories() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();
    for (final key in keys) {
      if (key.startsWith(_keyPrefix)) {
        await prefs.remove(key);
      }
    }
  }
}

/// 거절 예외
class RejectionException implements Exception {
  final String message;
  RejectionException(this.message);

  @override
  String toString() => 'RejectionException: $message';
}
