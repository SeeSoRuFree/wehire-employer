import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../models/trust_badge.dart';

/// 신뢰도 뱃지 칩 위젯
///
/// 20개 뱃지 타입을 표시하는 컴팩트한 칩
/// 강조 뱃지는 더 눈에 띄는 스타일 적용
class TrustBadgeChip extends StatelessWidget {
  final TrustBadge badge;
  final bool compact;  // 컴팩트 모드 (카드용)
  final VoidCallback? onTap;

  const TrustBadgeChip({
    super.key,
    required this.badge,
    this.compact = false,
    this.onTap,
  });

  // Design constants for badge appearance
  static const double _iconSizeCompact = 24.0;      // 14px → 24px (적당한 강조)
  static const double _iconSizeNormal = 32.0;       // 16px → 32px
  static const double _iconPaddingCompact = 6.0;    // Padding inside icon circle
  static const double _iconPaddingNormal = 8.0;
  static const double _containerPaddingCompact = 8.0;  // Horizontal padding
  static const double _containerPaddingNormal = 12.0;
  static const double _gapCompact = 6.0;            // Gap between icon and label
  static const double _gapNormal = 8.0;

  @override
  Widget build(BuildContext context) {
    final isHighlighted = badge.isHighlighted;

    // Size calculations
    final iconSize = compact ? _iconSizeCompact : _iconSizeNormal;
    final iconPadding = compact ? _iconPaddingCompact : _iconPaddingNormal;
    final containerPadding = compact ? _containerPaddingCompact : _containerPaddingNormal;
    final gap = compact ? _gapCompact : _gapNormal;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: containerPadding,
          vertical: compact ? 6 : 8,
        ),
        decoration: BoxDecoration(
          color: isHighlighted
              ? badge.color.withAlpha(180)
              : badge.color.withAlpha(30),  // Slightly more visible
          borderRadius: BorderRadius.circular(compact ? 16 : 20),  // More rounded
          border: Border.all(
            color: badge.color,
            width: isHighlighted ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: badge.color.withAlpha(isHighlighted ? 60 : 30),
              blurRadius: isHighlighted ? 6 : 3,
              offset: Offset(0, isHighlighted ? 3 : 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // === ICON SECTION (Badge-like circular container) ===
            Container(
              width: iconSize + (iconPadding * 2),
              height: iconSize + (iconPadding * 2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isHighlighted
                    ? Colors.white.withAlpha(51)  // Subtle highlight for icon background
                    : badge.color.withAlpha(102),  // More visible icon circle
                // Optional: Add gradient for highlighted badges
                gradient: isHighlighted
                    ? RadialGradient(
                        colors: [
                          Colors.white.withAlpha(76),
                          Colors.white.withAlpha(25),
                        ],
                      )
                    : null,
              ),
              child: Center(
                child: Icon(
                  badge.icon,
                  size: iconSize,
                  color: isHighlighted ? Colors.white : badge.color,
                ),
              ),
            ),

            SizedBox(width: gap),

            // === LABEL SECTION ===
            Text(
              badge.label,
              style: GoogleFonts.notoSansKr(
                fontSize: compact ? 11 : 12,
                fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w600,
                color: isHighlighted ? Colors.white : badge.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 뱃지 상세 정보 다이얼로그
class TrustBadgeDetailDialog extends StatelessWidget {
  final TrustBadge badge;

  const TrustBadgeDetailDialog({
    super.key,
    required this.badge,
  });

  static Future<void> show(BuildContext context, TrustBadge badge) {
    return showDialog(
      context: context,
      builder: (context) => TrustBadgeDetailDialog(badge: badge),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 아이콘
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: badge.color.withAlpha(25),
                shape: BoxShape.circle,
              ),
              child: Icon(
                badge.icon,
                size: 48,
                color: badge.color,
              ),
            ),

            const SizedBox(height: 16),

            // 라벨
            Text(
              badge.label,
              style: GoogleFonts.notoSansKr(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: badge.color,
              ),
            ),

            const SizedBox(height: 8),

            // 설명
            Text(
              badge.description,
              textAlign: TextAlign.center,
              style: GoogleFonts.notoSansKr(
                fontSize: 14,
                color: Colors.grey[700],
                height: 1.5,
              ),
            ),

            const SizedBox(height: 24),

            // 닫기 버튼
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: badge.color,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  '확인',
                  style: GoogleFonts.notoSansKr(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 뱃지 목록 위젯 (Wrap으로 자동 배치)
class TrustBadgeList extends StatelessWidget {
  final List<TrustBadge> badges;
  final bool compact;
  final bool showDetailsOnTap;  // 탭 시 상세 정보 표시 여부

  const TrustBadgeList({
    super.key,
    required this.badges,
    this.compact = false,
    this.showDetailsOnTap = true,
  });

  @override
  Widget build(BuildContext context) {
    if (badges.isEmpty) {
      return const SizedBox.shrink();
    }

    return Wrap(
      spacing: compact ? 6 : 8,
      runSpacing: compact ? 6 : 8,
      children: badges.map((badge) {
        return TrustBadgeChip(
          badge: badge,
          compact: compact,
          onTap: showDetailsOnTap
              ? () => TrustBadgeDetailDialog.show(context, badge)
              : null,
        );
      }).toList(),
    );
  }
}

/// 뱃지 카테고리 섹션 (카테고리별로 그룹화하여 표시)
class TrustBadgeCategorySection extends StatelessWidget {
  final List<TrustBadge> badges;

  const TrustBadgeCategorySection({
    super.key,
    required this.badges,
  });

  @override
  Widget build(BuildContext context) {
    // 카테고리별로 그룹화
    final Map<BadgeCategory, List<TrustBadge>> grouped = {};
    for (final badge in badges) {
      grouped.putIfAbsent(badge.category, () => []).add(badge);
    }

    // 카테고리 이름 맵핑
    final categoryNames = {
      BadgeCategory.reliability: '성실성',
      BadgeCategory.professional: '전문성',
      BadgeCategory.reputation: '평판',
      BadgeCategory.payment: '지불 신뢰도',
      BadgeCategory.environment: '근무 환경',
      BadgeCategory.trustworthy: '신뢰성',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: grouped.entries.map((entry) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 카테고리 타이틀
              Text(
                categoryNames[entry.key] ?? '',
                style: GoogleFonts.notoSansKr(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 8),

              // 뱃지 목록
              TrustBadgeList(
                badges: entry.value,
                compact: false,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
