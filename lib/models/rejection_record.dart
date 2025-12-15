/// 거절 기록 모델
/// 사용자의 매칭 거절 히스토리 추적
class RejectionRecord {
  final String id;
  final String userId; // 거절한 사용자 ID
  final String matchId; // 매칭 ID
  final DateTime rejectedAt; // 거절 시각
  final String? reason; // 거절 사유 (선택)
  final String? targetId; // 거절 대상 ID (상대방)
  final String? targetName; // 거절 대상 이름

  const RejectionRecord({
    required this.id,
    required this.userId,
    required this.matchId,
    required this.rejectedAt,
    this.reason,
    this.targetId,
    this.targetName,
  });

  /// JSON으로 변환
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'matchId': matchId,
      'rejectedAt': rejectedAt.toIso8601String(),
      'reason': reason,
      'targetId': targetId,
      'targetName': targetName,
    };
  }

  /// JSON에서 생성
  factory RejectionRecord.fromJson(Map<String, dynamic> json) {
    return RejectionRecord(
      id: json['id'] as String,
      userId: json['userId'] as String,
      matchId: json['matchId'] as String,
      rejectedAt: DateTime.parse(json['rejectedAt'] as String),
      reason: json['reason'] as String?,
      targetId: json['targetId'] as String?,
      targetName: json['targetName'] as String?,
    );
  }

  /// 새로운 거절 기록 생성
  factory RejectionRecord.create({
    required String userId,
    required String matchId,
    String? reason,
    String? targetId,
    String? targetName,
  }) {
    return RejectionRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      matchId: matchId,
      rejectedAt: DateTime.now(),
      reason: reason,
      targetId: targetId,
      targetName: targetName,
    );
  }

  @override
  String toString() {
    return 'RejectionRecord(id: $id, userId: $userId, matchId: $matchId, '
        'rejectedAt: $rejectedAt, reason: $reason)';
  }
}

/// 거절 사유 (선택 옵션)
class RejectionReason {
  static const String distanceTooFar = '거리가 너무 멀어요';
  static const String salaryTooLow = '급여가 맞지 않아요';
  static const String timeNotSuitable = '근무 시간이 맞지 않아요';
  static const String betterOption = '더 나은 조건을 찾았어요';
  static const String lackOfInfo = '정보가 부족해요';
  static const String other = '기타';

  static List<String> get all => [
        distanceTooFar,
        salaryTooLow,
        timeNotSuitable,
        betterOption,
        lackOfInfo,
        other,
      ];
}
