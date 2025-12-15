import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../models/candidate.dart';
import '../deposit_badge_widget.dart';
import '../trust_badge_chip.dart';

/// 후보자 카드 위젯
class CandidateCardWidget extends StatelessWidget {
  final Candidate candidate;
  final VoidCallback? onTap;
  final bool isSelected;
  final bool showMatchScore;

  const CandidateCardWidget({
    super.key,
    required this.candidate,
    this.onTap,
    this.isSelected = false,
    this.showMatchScore = true,
  });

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
            color: isSelected ? AppColors.deepPurple : Colors.transparent,
            width: 2,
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
                // 이니셜 아바타
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Text(
                      candidate.nameInitial,
                      style: const TextStyle(
                        fontSize: 24,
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
                            candidate.name,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.deepPurple.withAlpha(25),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${candidate.experienceYears}년차',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: AppColors.deepPurple,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        candidate.position,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.grey600,
                            ),
                      ),
                    ],
                  ),
                ),
                // 디파짓 뱃지 + 매치 점수 또는 선택 체크
                if (isSelected)
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: AppColors.deepPurple,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 18,
                    ),
                  )
                else
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 디파짓 뱃지 (작은 사이즈)
                      if (candidate.hasActiveDeposit) ...[
                        DepositBadgeWidget(
                          deposit: candidate.depositInfo,
                          size: DepositBadgeSize.small,
                          showAmount: false,
                        ),
                        if (showMatchScore) const SizedBox(width: 6),
                      ],
                      // 매치 점수
                      if (showMatchScore)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _getMatchScoreColor(candidate.matchScore)
                                .withAlpha(25),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.auto_awesome,
                                size: 14,
                                color: _getMatchScoreColor(candidate.matchScore),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${candidate.matchScore.toInt()}%',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: _getMatchScoreColor(
                                          candidate.matchScore),
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 12),
            // 하단 정보 행
            Row(
              children: [
                // 평점
                if (candidate.rating != null) ...[
                  Icon(
                    Icons.star,
                    color: Colors.amber[600],
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    candidate.rating!.toStringAsFixed(1),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Text(
                    ' (${candidate.reviewCount})',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.grey600,
                        ),
                  ),
                  const SizedBox(width: 12),
                ],
                // 희망 지역
                Icon(
                  Icons.location_on_outlined,
                  size: 14,
                  color: AppColors.grey600,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    candidate.preferredRegions.take(2).join(', '),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.grey600,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // 급여 및 근무형태
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.lightGrey,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.work_outline,
                        size: 14,
                        color: AppColors.grey600,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        candidate.preferredWorkType,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.charcoalGrey,
                            ),
                      ),
                    ],
                  ),
                  Text(
                    '희망 ${candidate.formattedSalary}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.deepPurple,
                        ),
                  ),
                ],
              ),
            ),
            // 신뢰도 뱃지 (상위 3개)
            if (candidate.earnedBadges.isNotEmpty) ...[
              const SizedBox(height: 12),
              TrustBadgeList(
                badges: candidate.topBadges(3),
                compact: true,
                showDetailsOnTap: false,
              ),
            ],
            // 자격증
            if (candidate.certifications.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: candidate.certifications.take(3).map((cert) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warmOrange.withAlpha(25),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      cert,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.warmOrange,
                            fontSize: 11,
                          ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getMatchScoreColor(double score) {
    if (score >= 90) return Colors.green;
    if (score >= 80) return AppColors.deepPurple;
    if (score >= 70) return AppColors.warmOrange;
    return AppColors.grey600;
  }
}
