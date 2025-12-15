import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/review.dart';

/// 개별 리뷰를 표시하는 카드 위젯
///
/// 별점, 코멘트, 작성자 정보를 표시하며
/// 민감 리뷰의 경우 블러 처리
class ReviewCardWidget extends StatelessWidget {
  final Review review;

  const ReviewCardWidget({
    super.key,
    required this.review,
  });

  @override
  Widget build(BuildContext context) {
    if (review.isBlurred) {
      return _buildBlurredCard();
    } else {
      return _buildNormalCard();
    }
  }

  /// 일반 리뷰 카드
  Widget _buildNormalCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.grey300,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.charcoalGrey.withAlpha(15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 작성자 정보
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.grey100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  review.reviewerInitials,
                  style: GoogleFonts.notoSansKr(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.charcoalGrey,
                  ),
                ),
              ),
              if (review.workPeriod != null) ...[
                const SizedBox(width: 8),
                Text(
                  '근무 ${review.workPeriod}',
                  style: GoogleFonts.notoSansKr(
                    fontSize: 12,
                    color: AppColors.grey600,
                  ),
                ),
              ],
              const Spacer(),
              Text(
                review.formattedDate,
                style: GoogleFonts.notoSansKr(
                  fontSize: 12,
                  color: AppColors.grey500,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // 별점 항목들
          if (review.type == ReviewType.employerToSeeker) ...[
            _buildRatingItem('근태', review.ratings.attendance),
            const SizedBox(height: 8),
            _buildRatingItem('업무완결성', review.ratings.workCompletion),
            const SizedBox(height: 8),
            _buildRatingItem('동료관계', review.ratings.teamwork),
          ] else ...[
            _buildRatingItem('병원장', review.ratings.management),
            const SizedBox(height: 8),
            _buildRatingItem('동료', review.ratings.colleagues),
            const SizedBox(height: 8),
            _buildRatingItem('근무환경', review.ratings.environment),
          ],

          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 16),

          // 코멘트
          Text(
            review.comment,
            style: GoogleFonts.notoSansKr(
              fontSize: 14,
              height: 1.6,
              color: AppColors.charcoalGrey,
            ),
          ),
        ],
      ),
    );
  }

  /// 블러 처리된 리뷰 카드
  Widget _buildBlurredCard() {
    return Stack(
      children: [
        // 원본 콘텐츠 (블러 처리)
        ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
          child: Opacity(
            opacity: 0.3,
            child: _buildNormalCard(),
          ),
        ),

        // 오버레이
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: AppColors.white.withAlpha(230),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.grey400,
                  width: 1.5,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.visibility_off,
                    size: 32,
                    color: AppColors.grey600,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '사용자 요청에 의해 가려짐',
                    style: GoogleFonts.notoSansKr(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.charcoalGrey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '민감한 내용이 포함되어 있습니다',
                    style: GoogleFonts.notoSansKr(
                      fontSize: 13,
                      color: AppColors.grey600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// 개별 별점 항목
  Widget _buildRatingItem(String label, double rating) {
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: GoogleFonts.notoSansKr(
              fontSize: 13,
              color: AppColors.grey700,
            ),
          ),
        ),
        const SizedBox(width: 12),
        // 별 5개 표시
        Row(
          children: List.generate(5, (index) {
            final starValue = index + 1;
            final isFilled = rating >= starValue;
            final isHalf = !isFilled && rating >= starValue - 0.5;

            return Icon(
              isHalf
                  ? Icons.star_half
                  : (isFilled ? Icons.star : Icons.star_border),
              size: 18,
              color: AppColors.warning,
            );
          }),
        ),
        const SizedBox(width: 8),
        Text(
          rating.toStringAsFixed(1),
          style: GoogleFonts.notoSansKr(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.charcoalGrey,
          ),
        ),
      ],
    );
  }
}
