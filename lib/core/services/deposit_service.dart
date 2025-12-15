import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/deposit.dart';

/// 디파짓 관리 서비스
class DepositService {
  static final DepositService _instance = DepositService._internal();
  factory DepositService() => _instance;
  DepositService._internal();

  static const String _keyPrefix = 'deposit_';
  static const String _keyUserDeposits = 'user_deposits_';
  static const int _maxHistoryCount = 50;

  /// 새 디파짓 생성
  Future<Deposit> createDeposit({
    required String userId,
    String? contractId,
  }) async {
    final deposit = Deposit.create(
      userId: userId,
      contractId: contractId,
    );

    await _saveDeposit(deposit);
    await _addToUserHistory(userId, deposit.id);

    return deposit;
  }

  /// 디파짓 지불 완료 처리
  Future<Deposit> markAsPaid({
    required String depositId,
    String? transactionId,
  }) async {
    final deposit = await getDeposit(depositId);
    if (deposit == null) {
      throw DepositException('디파짓을 찾을 수 없습니다: $depositId');
    }

    if (!deposit.isPending) {
      throw DepositException('이미 처리된 디파짓입니다: ${deposit.status.displayName}');
    }

    final paidDeposit = deposit.markAsPaid(transactionId: transactionId);
    await _saveDeposit(paidDeposit);

    return paidDeposit;
  }

  /// 디파짓 환불 처리
  Future<Deposit> refundDeposit(String depositId) async {
    final deposit = await getDeposit(depositId);
    if (deposit == null) {
      throw DepositException('디파짓을 찾을 수 없습니다: $depositId');
    }

    if (!deposit.isPaid) {
      throw DepositException('지불 완료된 디파짓만 환불할 수 있습니다');
    }

    final refundedDeposit = deposit.markAsRefunded();
    await _saveDeposit(refundedDeposit);

    return refundedDeposit;
  }

  /// 디파짓 몰수 처리 (노쇼)
  Future<Deposit> forfeitDeposit(String depositId) async {
    final deposit = await getDeposit(depositId);
    if (deposit == null) {
      throw DepositException('디파짓을 찾을 수 없습니다: $depositId');
    }

    if (!deposit.isPaid) {
      throw DepositException('지불 완료된 디파짓만 몰수할 수 있습니다');
    }

    final forfeitedDeposit = deposit.markAsForfeited();
    await _saveDeposit(forfeitedDeposit);

    return forfeitedDeposit;
  }

  /// 디파짓 조회
  Future<Deposit?> getDeposit(String depositId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_keyPrefix$depositId';
    final jsonString = prefs.getString(key);

    if (jsonString == null) return null;

    try {
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return Deposit.fromJson(json);
    } catch (e) {
      print('디파짓 파싱 오류: $e');
      return null;
    }
  }

  /// 사용자의 활성 디파짓 조회 (지불 완료 상태)
  Future<Deposit?> getActiveDeposit(String userId) async {
    final deposits = await getUserDeposits(userId);
    try {
      return deposits.firstWhere((d) => d.isActive);
    } catch (e) {
      return null;
    }
  }

  /// 사용자의 모든 디파짓 조회
  Future<List<Deposit>> getUserDeposits(String userId) async {
    final depositIds = await _getUserDepositIds(userId);
    final deposits = <Deposit>[];

    for (final id in depositIds) {
      final deposit = await getDeposit(id);
      if (deposit != null) {
        deposits.add(deposit);
      }
    }

    // 최신순 정렬
    deposits.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return deposits;
  }

  /// 계약 ID로 디파짓 조회
  Future<Deposit?> getDepositByContract(String contractId) async {
    // TODO: 효율성을 위해 인덱싱 개선 필요
    // 현재는 간단한 구현으로 모든 디파짓을 검색
    final prefs = await SharedPreferences.getInstance();
    final allKeys = prefs.getKeys();

    for (final key in allKeys) {
      if (key.startsWith(_keyPrefix)) {
        final deposit = await getDeposit(key.replaceFirst(_keyPrefix, ''));
        if (deposit?.contractId == contractId) {
          return deposit;
        }
      }
    }

    return null;
  }

  /// 디파짓 통계
  Future<DepositStats> getUserStats(String userId) async {
    final deposits = await getUserDeposits(userId);

    int totalPaid = 0;
    int totalRefunded = 0;
    int totalForfeited = 0;
    int pendingCount = 0;

    for (final deposit in deposits) {
      if (deposit.isPending) {
        pendingCount++;
      } else if (deposit.isPaid) {
        totalPaid += deposit.amount;
      } else if (deposit.isRefunded) {
        totalRefunded += deposit.amount;
      } else if (deposit.isForfeited) {
        totalForfeited += deposit.amount;
      }
    }

    return DepositStats(
      totalDeposits: deposits.length,
      pendingCount: pendingCount,
      totalPaid: totalPaid,
      totalRefunded: totalRefunded,
      totalForfeited: totalForfeited,
    );
  }

  /// 디파짓 삭제 (테스트/디버깅용)
  Future<void> deleteDeposit(String depositId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_keyPrefix$depositId';
    await prefs.remove(key);
  }

  /// 사용자의 모든 디파짓 삭제 (테스트/디버깅용)
  Future<void> clearUserDeposits(String userId) async {
    final deposits = await getUserDeposits(userId);
    for (final deposit in deposits) {
      await deleteDeposit(deposit.id);
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_keyUserDeposits$userId');
  }

  // Private 메서드들

  Future<void> _saveDeposit(Deposit deposit) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_keyPrefix${deposit.id}';
    final jsonString = jsonEncode(deposit.toJson());
    await prefs.setString(key, jsonString);
  }

  Future<List<String>> _getUserDepositIds(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_keyUserDeposits$userId';
    final jsonString = prefs.getString(key);

    if (jsonString == null) return [];

    try {
      final List<dynamic> ids = jsonDecode(jsonString);
      return ids.cast<String>();
    } catch (e) {
      print('사용자 디파짓 ID 파싱 오류: $e');
      return [];
    }
  }

  Future<void> _addToUserHistory(String userId, String depositId) async {
    final depositIds = await _getUserDepositIds(userId);

    if (!depositIds.contains(depositId)) {
      depositIds.insert(0, depositId);

      // 최대 개수 제한
      if (depositIds.length > _maxHistoryCount) {
        depositIds.removeRange(_maxHistoryCount, depositIds.length);
      }

      final prefs = await SharedPreferences.getInstance();
      final key = '$_keyUserDeposits$userId';
      await prefs.setString(key, jsonEncode(depositIds));
    }
  }
}

/// 디파짓 통계 클래스
class DepositStats {
  final int totalDeposits;
  final int pendingCount;
  final int totalPaid;
  final int totalRefunded;
  final int totalForfeited;

  const DepositStats({
    required this.totalDeposits,
    required this.pendingCount,
    required this.totalPaid,
    required this.totalRefunded,
    required this.totalForfeited,
  });

  int get activeAmount => totalPaid - totalRefunded - totalForfeited;
}

/// 디파짓 관련 예외
class DepositException implements Exception {
  final String message;
  DepositException(this.message);

  @override
  String toString() => 'DepositException: $message';
}
