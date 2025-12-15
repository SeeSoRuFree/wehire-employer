import 'package:flutter/material.dart';
import '../../../core/services/penalty_service.dart';
import '../../../models/user_penalty.dart';

/// 거절 횟수 카운터 위젯
/// 남은 거절 횟수를 색상으로 표시
class RejectionCounterWidget extends StatefulWidget {
  final String userId;
  final bool showIcon;
  final EdgeInsetsGeometry? padding;

  const RejectionCounterWidget({
    super.key,
    required this.userId,
    this.showIcon = true,
    this.padding,
  });

  @override
  State<RejectionCounterWidget> createState() => RejectionCounterWidgetState();
}

class RejectionCounterWidgetState extends State<RejectionCounterWidget> {
  final PenaltyService _penaltyService = PenaltyService();
  UserPenalty? _penalty;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPenalty();
  }

  Future<void> _loadPenalty() async {
    try {
      final penalty = await _penaltyService.getUserPenalty(widget.userId);
      if (mounted) {
        setState(() {
          _penalty = penalty;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// 페널티 정보 새로고침 (외부에서 호출 가능)
  Future<void> refresh() async {
    setState(() {
      _isLoading = true;
    });
    await _loadPenalty();
  }

  Color _getCounterColor(PenaltyLevel level) {
    switch (level) {
      case PenaltyLevel.safe:
        return Colors.green;
      case PenaltyLevel.warning:
        return Colors.orange;
      case PenaltyLevel.danger:
        return Colors.red;
    }
  }

  IconData _getCounterIcon(PenaltyLevel level) {
    switch (level) {
      case PenaltyLevel.safe:
        return Icons.check_circle_outline;
      case PenaltyLevel.warning:
        return Icons.warning_amber_outlined;
      case PenaltyLevel.danger:
        return Icons.error_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox(
        height: 32,
        width: 150,
        child: Center(
          child: SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    if (_penalty == null) {
      return const SizedBox.shrink();
    }

    // 페널티 상태일 때는 제한 메시지 표시
    if (_penalty!.isRestricted && _penalty!.isPenaltyActive) {
      final timeRemaining = _penalty!.timeUntilPenaltyEnd;
      final hours = timeRemaining?.inHours ?? 0;
      final minutes = (timeRemaining?.inMinutes ?? 0) % 60;

      return Container(
        padding: widget.padding ??
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.red, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.block, color: Colors.red, size: 18),
            const SizedBox(width: 8),
            Text(
              '매칭 제한 중 (${hours}시간 ${minutes}분 남음)',
              style: const TextStyle(
                color: Colors.red,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    final level = _penalty!.penaltyLevel;
    final color = _getCounterColor(level);
    final icon = _getCounterIcon(level);
    final remaining = _penalty!.remainingRejections;
    final max = _penalty!.maxRejections;

    return Container(
      padding: widget.padding ??
          const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.showIcon) ...[
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 8),
          ],
          Text(
            '남은 거절 횟수: $remaining/$max',
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// 간단한 거절 카운터 (숫자만)
class RejectionCountBadge extends StatelessWidget {
  final String userId;
  final bool showMax;

  const RejectionCountBadge({
    super.key,
    required this.userId,
    this.showMax = true,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserPenalty>(
      future: PenaltyService().getUserPenalty(userId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          );
        }

        final penalty = snapshot.data!;
        final remaining = penalty.remainingRejections;
        final max = penalty.maxRejections;
        final level = penalty.penaltyLevel;

        Color color;
        switch (level) {
          case PenaltyLevel.safe:
            color = Colors.green;
            break;
          case PenaltyLevel.warning:
            color = Colors.orange;
            break;
          case PenaltyLevel.danger:
            color = Colors.red;
            break;
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            showMax ? '$remaining/$max' : '$remaining',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      },
    );
  }
}
