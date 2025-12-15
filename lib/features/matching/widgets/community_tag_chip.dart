import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';

/// 커뮤니티 태그 칩 위젯
///
/// 구직자의 성향 태그와 근무 스타일 태그를 표시
/// aquaMint 색상의 테두리 스타일
class CommunityTagChip extends StatelessWidget {
  final String tag;
  final bool compact;  // 컴팩트 모드
  final VoidCallback? onTap;

  const CommunityTagChip({
    super.key,
    required this.tag,
    this.compact = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 10,
          vertical: compact ? 5 : 6,
        ),
        decoration: BoxDecoration(
          color: AppColors.aquaMint.withAlpha(25),  // 연한 warmOrange
          borderRadius: BorderRadius.circular(compact ? 14 : 16),
          border: Border.all(
            color: AppColors.aquaMint,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 태그 아이콘
            Icon(
              _getIconForTag(tag),
              size: compact ? 12 : 14,
              color: AppColors.aquaMint,
            ),
            SizedBox(width: compact ? 3 : 4),

            // 태그 텍스트
            Text(
              tag,
              style: GoogleFonts.notoSansKr(
                fontSize: compact ? 11 : 12,
                fontWeight: FontWeight.w600,
                color: AppColors.aquaMint,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 태그별 아이콘 매핑
  IconData _getIconForTag(String tag) {
    // 성향 태그
    if (tag.contains('꼼꼼')) return Icons.done_all;
    if (tag.contains('적응력')) return Icons.trending_up;
    if (tag.contains('긍정적')) return Icons.sentiment_satisfied_alt;
    if (tag.contains('팀워크')) return Icons.groups;
    if (tag.contains('책임감')) return Icons.verified_user;
    if (tag.contains('소통')) return Icons.forum;
    if (tag.contains('배움')) return Icons.school;
    if (tag.contains('문제 해결')) return Icons.lightbulb;

    // 근무 스타일 태그
    if (tag.contains('장기')) return Icons.calendar_month;
    if (tag.contains('파트타임')) return Icons.schedule;
    if (tag.contains('당일')) return Icons.today;
    if (tag.contains('주말')) return Icons.weekend;
    if (tag.contains('야간')) return Icons.nightlight;

    // 기본 아이콘
    return Icons.tag;
  }
}

/// 커뮤니티 태그 목록 위젯
class CommunityTagList extends StatelessWidget {
  final List<String> tags;
  final bool compact;
  final int? maxDisplay;  // 최대 표시 개수 (null이면 전체)

  const CommunityTagList({
    super.key,
    required this.tags,
    this.compact = false,
    this.maxDisplay,
  });

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty) {
      return const SizedBox.shrink();
    }

    final displayTags = maxDisplay != null
        ? tags.take(maxDisplay!).toList()
        : tags;

    final hasMore = maxDisplay != null && tags.length > maxDisplay!;

    return Wrap(
      spacing: compact ? 4 : 6,
      runSpacing: compact ? 4 : 6,
      children: [
        ...displayTags.map((tag) {
          return CommunityTagChip(
            tag: tag,
            compact: compact,
          );
        }),
        if (hasMore)
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 8 : 10,
              vertical: compact ? 5 : 6,
            ),
            decoration: BoxDecoration(
              color: AppColors.grey300.withAlpha(80),
              borderRadius: BorderRadius.circular(compact ? 14 : 16),
            ),
            child: Text(
              '+${tags.length - maxDisplay!}',
              style: GoogleFonts.notoSansKr(
                fontSize: compact ? 11 : 12,
                fontWeight: FontWeight.w600,
                color: AppColors.grey600,
              ),
            ),
          ),
      ],
    );
  }
}

/// 커뮤니티 태그 섹션 (성향/스타일 구분)
class CommunityTagSection extends StatelessWidget {
  final List<String> communityTags;   // 성향 태그
  final List<String> workStyleTags;   // 근무 스타일 태그

  const CommunityTagSection({
    super.key,
    required this.communityTags,
    required this.workStyleTags,
  });

  @override
  Widget build(BuildContext context) {
    final hasAnyTags = communityTags.isNotEmpty || workStyleTags.isNotEmpty;

    if (!hasAnyTags) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 성향 태그
        if (communityTags.isNotEmpty) ...[
          Text(
            '커뮤니티 성향',
            style: GoogleFonts.notoSansKr(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.charcoalGrey,
            ),
          ),
          const SizedBox(height: 8),
          CommunityTagList(tags: communityTags),
          if (workStyleTags.isNotEmpty) const SizedBox(height: 16),
        ],

        // 근무 스타일 태그
        if (workStyleTags.isNotEmpty) ...[
          Text(
            '근무 스타일',
            style: GoogleFonts.notoSansKr(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.charcoalGrey,
            ),
          ),
          const SizedBox(height: 8),
          CommunityTagList(tags: workStyleTags),
        ],
      ],
    );
  }
}

/// 태그 선택 위젯 (온보딩용 - 향후 구직자 앱에서 사용)
class CommunityTagSelector extends StatefulWidget {
  final List<String> availableTags;
  final List<String> selectedTags;
  final int maxSelection;
  final ValueChanged<List<String>> onChanged;

  const CommunityTagSelector({
    super.key,
    required this.availableTags,
    required this.selectedTags,
    this.maxSelection = 3,
    required this.onChanged,
  });

  @override
  State<CommunityTagSelector> createState() => _CommunityTagSelectorState();
}

class _CommunityTagSelectorState extends State<CommunityTagSelector> {
  late List<String> _selectedTags;

  @override
  void initState() {
    super.initState();
    _selectedTags = List.from(widget.selectedTags);
  }

  void _toggleTag(String tag) {
    setState(() {
      if (_selectedTags.contains(tag)) {
        _selectedTags.remove(tag);
      } else {
        if (_selectedTags.length < widget.maxSelection) {
          _selectedTags.add(tag);
        }
      }
      widget.onChanged(_selectedTags);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 선택 카운터
        Row(
          children: [
            Text(
              '태그 선택',
              style: GoogleFonts.notoSansKr(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.charcoalGrey,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${_selectedTags.length}/${widget.maxSelection}',
              style: GoogleFonts.notoSansKr(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.aquaMint,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // 태그 목록
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: widget.availableTags.map((tag) {
            final isSelected = _selectedTags.contains(tag);
            final canSelect = _selectedTags.length < widget.maxSelection;

            return GestureDetector(
              onTap: () => _toggleTag(tag),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.aquaMint
                      : AppColors.aquaMint.withAlpha(25),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.aquaMint,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isSelected)
                      const Padding(
                        padding: EdgeInsets.only(right: 4),
                        child: Icon(
                          Icons.check_circle,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    Text(
                      tag,
                      style: GoogleFonts.notoSansKr(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? Colors.white
                            : AppColors.aquaMint,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),

        // 안내 메시지
        if (_selectedTags.length >= widget.maxSelection) ...[
          const SizedBox(height: 12),
          Text(
            '최대 ${widget.maxSelection}개까지 선택 가능합니다',
            style: GoogleFonts.notoSansKr(
              fontSize: 12,
              color: AppColors.grey600,
            ),
          ),
        ],
      ],
    );
  }
}
