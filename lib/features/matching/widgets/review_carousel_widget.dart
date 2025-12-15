import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:carousel_slider/carousel_slider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/review.dart';
import 'review_card_widget.dart';

/// 리뷰 캐러셀 위젯
///
/// carousel_slider를 사용하여 리뷰를 좌우 스크롤 형태로 표시
/// 페이지 인디케이터 포함
class ReviewCarouselWidget extends StatefulWidget {
  final List<Review> reviews;
  final ReviewType reviewType;

  const ReviewCarouselWidget({
    super.key,
    required this.reviews,
    required this.reviewType,
  });

  @override
  State<ReviewCarouselWidget> createState() => _ReviewCarouselWidgetState();
}

class _ReviewCarouselWidgetState extends State<ReviewCarouselWidget> {
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    // 리뷰가 없을 때
    if (widget.reviews.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      children: [
        // 캐러셀
        CarouselSlider.builder(
          itemCount: widget.reviews.length,
          itemBuilder: (context, index, realIndex) {
            return ReviewCardWidget(
              review: widget.reviews[index],
            );
          },
          options: CarouselOptions(
            height: 320,
            viewportFraction: 0.9,
            enlargeCenterPage: true,
            enableInfiniteScroll: false,
            onPageChanged: (index, reason) {
              setState(() {
                _currentPage = index;
              });
            },
          ),
        ),

        const SizedBox(height: 16),

        // 페이지 인디케이터
        _buildPageIndicator(),
      ],
    );
  }

  /// 페이지 인디케이터 (1/5, 2/5 등)
  Widget _buildPageIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // 점 인디케이터
        Row(
          children: List.generate(
            widget.reviews.length,
            (index) => Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _currentPage == index
                    ? AppColors.electricBlue
                    : AppColors.grey300,
              ),
            ),
          ),
        ),

        const SizedBox(width: 12),

        // 숫자 인디케이터
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.grey100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '${_currentPage + 1}/${widget.reviews.length}',
            style: GoogleFonts.notoSansKr(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.grey700,
            ),
          ),
        ),
      ],
    );
  }

  /// 빈 상태 (리뷰 없을 때)
  Widget _buildEmptyState() {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.grey50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.grey300,
          width: 1,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.rate_review_outlined,
              size: 48,
              color: AppColors.grey400,
            ),
            const SizedBox(height: 12),
            Text(
              '아직 작성된 리뷰가 없습니다',
              style: GoogleFonts.notoSansKr(
                fontSize: 14,
                color: AppColors.grey600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
