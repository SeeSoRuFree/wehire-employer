import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/matching_preference_service.dart';
import '../../../models/matching_type.dart';

class MatchingTypeSelectionScreen extends StatefulWidget {
  const MatchingTypeSelectionScreen({super.key});

  @override
  State<MatchingTypeSelectionScreen> createState() =>
      _MatchingTypeSelectionScreenState();
}

class _MatchingTypeSelectionScreenState
    extends State<MatchingTypeSelectionScreen> {
  MatchingType? _selectedType;
  bool _isLoading = false;

  Future<void> _onConfirm() async {
    if (_selectedType == null) return;

    setState(() {
      _isLoading = true;
    });

    await MatchingPreferenceService.instance.setMatchingType(_selectedType!);

    if (mounted) {
      context.go('/matching');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),

              // 헤더
              Text(
                '어떤 방식으로\n인력을 채용하시겠어요?',
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      height: 1.3,
                    ),
              ),
              const SizedBox(height: 12),
              Text(
                '언제든 설정에서 변경할 수 있어요',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.grey600,
                    ),
              ),

              const SizedBox(height: 40),

              // 선택 카드들
              Expanded(
                child: Column(
                  children: [
                    // 바로 매칭형 카드
                    _buildMatchingTypeCard(
                      type: MatchingType.instant,
                      icon: Icons.flash_on,
                      title: '바로 매칭',
                      subtitle: '급할 때 빠르게!',
                      description:
                          '조건만 설정하면 바로 프로가 매칭됩니다\n당일/단기 인력이 필요할 때 추천',
                      features: ['즉시 매칭', '당일 채용', '간편 결제'],
                      gradientColors: [
                        AppColors.deepPurple,
                        AppColors.warmOrange,
                      ],
                    ),

                    const SizedBox(height: 16),

                    // 인터뷰형 카드
                    _buildMatchingTypeCard(
                      type: MatchingType.interview,
                      icon: Icons.assignment,
                      title: '인터뷰 매칭',
                      subtitle: '신중하게 선택!',
                      description:
                          '후보자 리스트를 보고 면접 후 채용\n풀타임/파트타임 채용에 추천',
                      features: ['후보자 검색', '면접 진행', 'ATS 관리'],
                      gradientColors: [
                        const Color(0xFF0057FF),
                        const Color(0xFF00C897),
                      ],
                    ),
                  ],
                ),
              ),

              // 확인 버튼
              GradientButton(
                text: '선택 완료',
                onPressed: _selectedType != null ? _onConfirm : null,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMatchingTypeCard({
    required MatchingType type,
    required IconData icon,
    required String title,
    required String subtitle,
    required String description,
    required List<String> features,
    required List<Color> gradientColors,
  }) {
    final isSelected = _selectedType == type;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedType = type;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? gradientColors[0] : AppColors.grey400,
              width: isSelected ? 2.5 : 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: gradientColors[0].withAlpha(51),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withAlpha(13),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Stack(
            children: [
              // 선택 체크 표시
              if (isSelected)
                Positioned(
                  top: 16,
                  right: 16,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: gradientColors),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),

              // 카드 내용
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 아이콘
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isSelected
                              ? gradientColors
                              : [AppColors.grey400, AppColors.grey400],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        icon,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // 타이틀
                    Row(
                      children: [
                        Text(
                          title,
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: isSelected
                                        ? gradientColors[0]
                                        : AppColors.charcoalGrey,
                                  ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? gradientColors[0].withAlpha(25)
                                : AppColors.lightGrey,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            subtitle,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: isSelected
                                          ? gradientColors[0]
                                          : AppColors.grey600,
                                      fontWeight: FontWeight.w600,
                                    ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // 설명
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.grey600,
                            height: 1.5,
                          ),
                    ),

                    const Spacer(),

                    // 기능 태그들
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: features.map((feature) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? gradientColors[0].withAlpha(13)
                                : AppColors.lightGrey,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            feature,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: isSelected
                                          ? gradientColors[0]
                                          : AppColors.grey600,
                                    ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
