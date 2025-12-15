import 'dart:async';
import '../../models/user_penalty.dart';

/// 사용자 패널티 관리 서비스
///
/// 기능:
/// - 거절 횟수 추적 (최대 5회)
/// - 24시간 매칭 제한 적용
/// - 패널티 상태 조회
class PenaltyService {
  // Mock 저장소 (추후 실제 DB 연동)
  static final Map<String, UserPenalty> _penalties = {};

  /// 사용자 패널티 정보 조회
  Future<UserPenalty> getUserPenalty(String userId) async {
    await Future.delayed(const Duration(milliseconds: 100));

    if (!_penalties.containsKey(userId)) {
      _penalties[userId] = UserPenalty.initial(userId);
    }

    final penalty = _penalties[userId]!;

    // 제한 시간이 지났으면 자동 해제
    if (penalty.isRestricted && !penalty.isPenaltyActive) {
      _penalties[userId] = penalty.clearPenalty();
    }

    return _penalties[userId]!;
  }

  /// 거절 가능 여부 확인
  Future<bool> canReject(String userId) async {
    final penalty = await getUserPenalty(userId);
    return !penalty.isRestricted && penalty.rejectionCount < 5;
  }

  /// 거절 횟수 증가
  Future<UserPenalty> incrementRejectionCount(String userId) async {
    final penalty = await getUserPenalty(userId);
    _penalties[userId] = penalty.incrementRejection();
    return _penalties[userId]!;
  }

  /// 패널티 적용 (강제 제한)
  Future<void> applyPenalty(String userId) async {
    final now = DateTime.now();

    _penalties[userId] = UserPenalty(
      userId: userId,
      rejectionCount: 5,
      isRestricted: true,
      penaltyUntil: now.add(const Duration(hours: 24)),
    );
  }

  /// 패널티 초기화 (테스트용)
  Future<void> resetPenalty(String userId) async {
    _penalties[userId] = UserPenalty.initial(userId);
  }
}
