/// 사용자 페널티 모델
/// 거절 횟수 추적 및 24시간 제한 관리
class UserPenalty {
  final String userId;
  final int rejectionCount; // 현재 거절 횟수
  final int maxRejections; // 최대 거절 횟수 (5회)
  final DateTime? penaltyUntil; // 페널티 종료 시각
  final bool isRestricted; // 현재 제한 상태

  const UserPenalty({
    required this.userId,
    required this.rejectionCount,
    this.maxRejections = 5,
    this.penaltyUntil,
    this.isRestricted = false,
  });

  /// 남은 거절 횟수
  int get remainingRejections => maxRejections - rejectionCount;

  /// 거절 가능 여부
  bool get canReject => rejectionCount < maxRejections && !isRestricted;

  /// 페널티 활성 여부 (24시간 이내)
  bool get isPenaltyActive {
    if (penaltyUntil == null) return false;
    return DateTime.now().isBefore(penaltyUntil!);
  }

  /// 페널티 종료까지 남은 시간
  Duration? get timeUntilPenaltyEnd {
    if (penaltyUntil == null) return null;
    final remaining = penaltyUntil!.difference(DateTime.now());
    return remaining.isNegative ? null : remaining;
  }

  /// 거절 카운터 색상 (초록/노랑/빨강)
  PenaltyLevel get penaltyLevel {
    if (remainingRejections >= 4) return PenaltyLevel.safe;
    if (remainingRejections >= 2) return PenaltyLevel.warning;
    return PenaltyLevel.danger;
  }

  /// 새로운 거절 추가
  UserPenalty incrementRejection() {
    final newCount = rejectionCount + 1;
    final exceeded = newCount >= maxRejections;

    return UserPenalty(
      userId: userId,
      rejectionCount: newCount,
      maxRejections: maxRejections,
      penaltyUntil: exceeded ? DateTime.now().add(const Duration(hours: 24)) : penaltyUntil,
      isRestricted: exceeded,
    );
  }

  /// 페널티 해제 (24시간 경과 후)
  UserPenalty clearPenalty() {
    return UserPenalty(
      userId: userId,
      rejectionCount: 0, // 거절 횟수 초기화
      maxRejections: maxRejections,
      penaltyUntil: null,
      isRestricted: false,
    );
  }

  /// JSON으로 변환
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'rejectionCount': rejectionCount,
      'maxRejections': maxRejections,
      'penaltyUntil': penaltyUntil?.toIso8601String(),
      'isRestricted': isRestricted,
    };
  }

  /// JSON에서 생성
  factory UserPenalty.fromJson(Map<String, dynamic> json) {
    return UserPenalty(
      userId: json['userId'] as String,
      rejectionCount: json['rejectionCount'] as int,
      maxRejections: json['maxRejections'] as int? ?? 5,
      penaltyUntil: json['penaltyUntil'] != null
          ? DateTime.parse(json['penaltyUntil'] as String)
          : null,
      isRestricted: json['isRestricted'] as bool? ?? false,
    );
  }

  /// 초기 페널티 (신규 사용자)
  factory UserPenalty.initial(String userId) {
    return UserPenalty(
      userId: userId,
      rejectionCount: 0,
      maxRejections: 5,
    );
  }

  @override
  String toString() {
    return 'UserPenalty(userId: $userId, rejectionCount: $rejectionCount/$maxRejections, '
        'remaining: $remainingRejections, restricted: $isRestricted, '
        'penaltyUntil: $penaltyUntil)';
  }
}

/// 페널티 레벨 (색상 구분용)
enum PenaltyLevel {
  safe, // 초록색 (5~4회 남음)
  warning, // 노란색 (3~2회 남음)
  danger, // 빨간색 (1~0회 남음)
}
