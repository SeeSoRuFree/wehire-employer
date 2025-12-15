import 'package:flutter/material.dart';
import '../../../core/services/penalty_service.dart';
import '../../../models/user_penalty.dart';
import '../../../models/rejection_record.dart';

/// 거절 경고 다이얼로그
/// 거절 전 확인 및 경고 메시지 표시
class PenaltyWarningDialog {
  /// 거절 확인 다이얼로그 표시
  /// Returns: (confirmed, selectedReason)
  static Future<(bool, String?)> showRejectionConfirmation({
    required BuildContext context,
    required String userId,
    String? targetName,
  }) async {
    final penalty = await PenaltyService().getUserPenalty(userId);

    if (!penalty.canReject) {
      await showPenaltyRestrictionDialog(context, penalty);
      return (false, null);
    }

    final result = await showDialog<(bool, String?)>(
      context: context,
      builder: (context) => _RejectionConfirmDialog(
        penalty: penalty,
        targetName: targetName,
      ),
    );

    return result ?? (false, null);
  }

  /// 페널티 제한 안내 다이얼로그
  static Future<void> showPenaltyRestrictionDialog(
    BuildContext context,
    UserPenalty penalty,
  ) async {
    final timeRemaining = penalty.timeUntilPenaltyEnd;
    final hours = timeRemaining?.inHours ?? 0;
    final minutes = (timeRemaining?.inMinutes ?? 0) % 60;

    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: const Icon(
          Icons.block,
          color: Colors.red,
          size: 48,
        ),
        title: const Text(
          '거절 횟수 초과',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '더 이상 거절할 수 없습니다.',
              style: TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  const Text(
                    '24시간 동안 매칭이 제한됩니다',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '제한 해제까지: ${hours}시간 ${minutes}분',
                    style: TextStyle(
                      color: Colors.red[700],
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              '신중한 매칭으로 더 나은 경험을 만들어요',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }

  /// 페널티 적용 완료 알림
  static Future<void> showPenaltyAppliedDialog(BuildContext context) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: const Icon(
          Icons.warning_amber_rounded,
          color: Colors.orange,
          size: 48,
        ),
        title: const Text(
          '거절 횟수 제한',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '5회 거절 제한에 도달했습니다',
              style: TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16),
            Text(
              '24시간 후 다시 매칭을 시작할 수 있습니다.',
              style: TextStyle(fontSize: 14),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16),
            Text(
              '더 신중한 선택으로\n더 나은 매칭을 경험해보세요',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }
}

/// 거절 확인 다이얼로그 위젯
class _RejectionConfirmDialog extends StatefulWidget {
  final UserPenalty penalty;
  final String? targetName;

  const _RejectionConfirmDialog({
    required this.penalty,
    this.targetName,
  });

  @override
  State<_RejectionConfirmDialog> createState() => _RejectionConfirmDialogState();
}

class _RejectionConfirmDialogState extends State<_RejectionConfirmDialog> {
  String? _selectedReason;

  Color _getWarningColor() {
    switch (widget.penalty.penaltyLevel) {
      case PenaltyLevel.safe:
        return Colors.blue;
      case PenaltyLevel.warning:
        return Colors.orange;
      case PenaltyLevel.danger:
        return Colors.red;
    }
  }

  IconData _getWarningIcon() {
    switch (widget.penalty.penaltyLevel) {
      case PenaltyLevel.safe:
        return Icons.info_outline;
      case PenaltyLevel.warning:
        return Icons.warning_amber_outlined;
      case PenaltyLevel.danger:
        return Icons.error_outline;
    }
  }

  String _getWarningMessage() {
    final remaining = widget.penalty.remainingRejections;

    if (remaining <= 1) {
      return '마지막 거절입니다!\n다음 거절 시 24시간 동안 매칭이 제한됩니다.';
    } else if (remaining <= 2) {
      return '거절 횟수가 얼마 남지 않았습니다.\n신중하게 선택해주세요.';
    } else {
      return '정말 거절하시겠습니까?';
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getWarningColor();
    final icon = _getWarningIcon();
    final message = _getWarningMessage();
    final remaining = widget.penalty.remainingRejections;

    return AlertDialog(
      icon: Icon(icon, color: color, size: 40),
      title: Text(
        widget.targetName != null
            ? '${widget.targetName} 거절하기'
            : '매칭 거절',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              message,
              style: const TextStyle(fontSize: 15),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: color.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.numbers, color: color, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    '남은 거절 횟수: $remaining/${widget.penalty.maxRejections}',
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              '거절 사유 (선택)',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            ...RejectionReason.all.map((reason) => RadioListTile<String>(
              title: Text(reason, style: const TextStyle(fontSize: 14)),
              value: reason,
              groupValue: _selectedReason,
              onChanged: (value) {
                setState(() {
                  _selectedReason = value;
                });
              },
              dense: true,
              contentPadding: EdgeInsets.zero,
            )),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop((false, null)),
          child: const Text('취소'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop((true, _selectedReason)),
          style: FilledButton.styleFrom(
            backgroundColor: color,
          ),
          child: const Text('거절하기'),
        ),
      ],
    );
  }
}
