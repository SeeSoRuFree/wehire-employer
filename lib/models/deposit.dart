/// 노쇼 방지 디파짓 모델
class Deposit {
  final String id;
  final String userId;
  final int amount; // 50,000원 고정
  final DepositStatus status;
  final DateTime createdAt;
  final DateTime? paidAt;
  final DateTime? refundedAt;
  final DateTime? forfeitedAt;
  final String? contractId;
  final String? transactionId;

  const Deposit({
    required this.id,
    required this.userId,
    required this.amount,
    required this.status,
    required this.createdAt,
    this.paidAt,
    this.refundedAt,
    this.forfeitedAt,
    this.contractId,
    this.transactionId,
  });

  /// 새 디파짓 생성 팩토리
  factory Deposit.create({
    required String userId,
    String? contractId,
  }) {
    final now = DateTime.now();
    return Deposit(
      id: 'deposit_${userId}_${now.millisecondsSinceEpoch}',
      userId: userId,
      amount: 50000, // 고정 금액
      status: DepositStatus.pending,
      createdAt: now,
      contractId: contractId,
    );
  }

  /// 지불 완료 처리
  Deposit markAsPaid({String? transactionId}) {
    return Deposit(
      id: id,
      userId: userId,
      amount: amount,
      status: DepositStatus.paid,
      createdAt: createdAt,
      paidAt: DateTime.now(),
      contractId: contractId,
      transactionId: transactionId,
    );
  }

  /// 환불 처리
  Deposit markAsRefunded() {
    return Deposit(
      id: id,
      userId: userId,
      amount: amount,
      status: DepositStatus.refunded,
      createdAt: createdAt,
      paidAt: paidAt,
      refundedAt: DateTime.now(),
      contractId: contractId,
      transactionId: transactionId,
    );
  }

  /// 몰수 처리 (노쇼)
  Deposit markAsForfeited() {
    return Deposit(
      id: id,
      userId: userId,
      amount: amount,
      status: DepositStatus.forfeited,
      createdAt: createdAt,
      paidAt: paidAt,
      forfeitedAt: DateTime.now(),
      contractId: contractId,
      transactionId: transactionId,
    );
  }

  /// JSON 직렬화
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'amount': amount,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'paidAt': paidAt?.toIso8601String(),
      'refundedAt': refundedAt?.toIso8601String(),
      'forfeitedAt': forfeitedAt?.toIso8601String(),
      'contractId': contractId,
      'transactionId': transactionId,
    };
  }

  /// JSON 역직렬화
  factory Deposit.fromJson(Map<String, dynamic> json) {
    return Deposit(
      id: json['id'] as String,
      userId: json['userId'] as String,
      amount: json['amount'] as int,
      status: DepositStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => DepositStatus.pending,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      paidAt: json['paidAt'] != null
          ? DateTime.parse(json['paidAt'] as String)
          : null,
      refundedAt: json['refundedAt'] != null
          ? DateTime.parse(json['refundedAt'] as String)
          : null,
      forfeitedAt: json['forfeitedAt'] != null
          ? DateTime.parse(json['forfeitedAt'] as String)
          : null,
      contractId: json['contractId'] as String?,
      transactionId: json['transactionId'] as String?,
    );
  }

  /// 상태 체크 헬퍼
  bool get isPending => status == DepositStatus.pending;
  bool get isPaid => status == DepositStatus.paid;
  bool get isRefunded => status == DepositStatus.refunded;
  bool get isForfeited => status == DepositStatus.forfeited;
  bool get isActive => isPaid;

  @override
  String toString() {
    return 'Deposit(id: $id, userId: $userId, amount: $amount, status: $status)';
  }
}

/// 디파짓 상태
enum DepositStatus {
  pending, // 대기 중
  paid, // 지불 완료
  refunded, // 환불됨
  forfeited, // 몰수됨 (노쇼 시)
}

/// 디파짓 상태별 한글 표시
extension DepositStatusExtension on DepositStatus {
  String get displayName {
    switch (this) {
      case DepositStatus.pending:
        return '지불 대기';
      case DepositStatus.paid:
        return '지불 완료';
      case DepositStatus.refunded:
        return '환불 완료';
      case DepositStatus.forfeited:
        return '몰수됨';
    }
  }

  String get description {
    switch (this) {
      case DepositStatus.pending:
        return '디파짓 결제를 완료해주세요';
      case DepositStatus.paid:
        return '디파짓이 보관 중입니다';
      case DepositStatus.refunded:
        return '근무 완료로 환불되었습니다';
      case DepositStatus.forfeited:
        return '노쇼로 인해 몰수되었습니다';
    }
  }
}
