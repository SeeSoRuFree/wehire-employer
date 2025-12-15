import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../models/interview_request.dart';

/// 인터뷰 요청 카드 위젯
class InterviewRequestCard extends StatelessWidget {
  final InterviewRequest request;
  final VoidCallback? onTap;

  const InterviewRequestCard({
    super.key,
    required this.request,
    this.onTap,
  });

  Color get _statusColor {
    switch (request.status) {
      case InterviewRequestStatus.pending:
        return Colors.orange;
      case InterviewRequestStatus.interviewRequested:
        return AppColors.deepPurple;
      case InterviewRequestStatus.accepted:
        return Colors.blue;
      case InterviewRequestStatus.scheduling:
        return Colors.purple;
      case InterviewRequestStatus.scheduled:
        return AppColors.warmOrange;
      case InterviewRequestStatus.interviewCompleted:
        return Colors.blueGrey;
      case InterviewRequestStatus.passed:
        return Colors.green;
      case InterviewRequestStatus.rejected:
        return Colors.red;
      case InterviewRequestStatus.dropped:
        return AppColors.grey600;
    }
  }

  IconData get _statusIcon {
    switch (request.status) {
      case InterviewRequestStatus.pending:
        return Icons.hourglass_empty;
      case InterviewRequestStatus.interviewRequested:
        return Icons.send;
      case InterviewRequestStatus.accepted:
        return Icons.check_circle_outline;
      case InterviewRequestStatus.scheduling:
        return Icons.calendar_today;
      case InterviewRequestStatus.scheduled:
        return Icons.event_available;
      case InterviewRequestStatus.interviewCompleted:
        return Icons.fact_check;
      case InterviewRequestStatus.passed:
        return Icons.celebration;
      case InterviewRequestStatus.rejected:
        return Icons.close;
      case InterviewRequestStatus.dropped:
        return Icons.cancel_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _statusColor.withAlpha(76),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(13),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // 후보자 아바타
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      request.candidate.nameInitial,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // 후보자 정보
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            request.candidate.name,
                            style:
                                Theme.of(context).textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                          ),
                          if (request.isFromRecommendation) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.warmOrange.withAlpha(25),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '추천',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: AppColors.warmOrange,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${request.candidate.position} · ${request.candidate.experienceYears}년차',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.grey600,
                            ),
                      ),
                    ],
                  ),
                ),
                // 상태 뱃지
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _statusColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _statusIcon,
                        size: 14,
                        color: _statusColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        request.status.displayName,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: _statusColor,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // 하단 정보
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.lightGrey,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.access_time,
                    size: 14,
                    color: AppColors.grey600,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _formatDate(request.requestedAt),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.grey600,
                        ),
                  ),
                  if (request.scheduledAt != null) ...[
                    const SizedBox(width: 16),
                    Icon(
                      Icons.event,
                      size: 14,
                      color: AppColors.warmOrange,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _formatDateTime(request.scheduledAt!),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.warmOrange,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}';
  }

  String _formatDateTime(DateTime date) {
    return '${date.month}/${date.day} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
