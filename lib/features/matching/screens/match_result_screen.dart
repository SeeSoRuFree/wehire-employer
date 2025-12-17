import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/candidate.dart';
import '../../../models/review.dart';
import '../widgets/contract_signature_dialog.dart';
import '../widgets/deposit_badge_widget.dart';
import '../widgets/community_tag_chip.dart';
import '../widgets/trust_badge_chip.dart';
import '../widgets/review_carousel_widget.dart';

class MatchResultScreen extends StatefulWidget {
  const MatchResultScreen({super.key});

  @override
  State<MatchResultScreen> createState() => _MatchResultScreenState();
}

class _MatchResultScreenState extends State<MatchResultScreen> {
  // 매칭된 후보자 (mockCandidates 첫 번째 후보자 사용)
  late final Candidate candidate = mockCandidates[0];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // 3초 후 로딩 완료
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    });
  }

  void _showSignatureDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => ContractSignatureDialog(
        contractTitle: '근로계약서',
        candidateName: candidate.name,
        startDate: '2024.12.09',
        onComplete: () {
          context.push('/payment');
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('매칭 결과'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Stack(
        children: [
          // 매칭 결과 콘텐츠
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
            // 성공 메시지
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.celebration,
                    color: Colors.white,
                    size: 48,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '매칭 성공!',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '조건에 맞는 후보자를 찾았습니다',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withOpacity(0.9),
                        ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // 후보자 카드
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // 프로필 헤더
                    Row(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: AppColors.lightGrey,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.electricBlue,
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              candidate.nameInitial,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: AppColors.charcoalGrey,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                candidate.name,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  _buildBadge(context, candidate.position),
                                  const SizedBox(width: 8),
                                  _buildBadge(context, '경력 ${candidate.experienceYears}년'),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    // === 디파짓 뱃지 추가 ===
                    if (candidate.hasActiveDeposit) ...[
                      const SizedBox(height: 20),
                      DepositBadgeWidget(
                        deposit: candidate.depositInfo,
                        size: DepositBadgeSize.large,
                      ),
                    ],

                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 20),

                    // 상세 정보
                    _buildInfoRow(
                      context,
                      Icons.verified_outlined,
                      '자격증',
                      candidate.certifications.join(', '),
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow(
                      context,
                      Icons.location_on_outlined,
                      '선호 지역',
                      candidate.preferredRegions.join(', '),
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow(
                      context,
                      Icons.schedule_outlined,
                      '가능 근무',
                      candidate.preferredWorkType,
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow(
                      context,
                      Icons.payments_outlined,
                      '희망 급여',
                      candidate.formattedSalary,
                    ),
                    if (candidate.rating != null) ...[
                      const SizedBox(height: 16),
                      _buildInfoRow(
                        context,
                        Icons.star_outline,
                        '평점',
                        '${candidate.rating} (${candidate.reviewCount}건)',
                      ),
                    ],

                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 20),

                    // === 커뮤니티 태그 섹션 ===
                    if (candidate.communityTags.isNotEmpty ||
                        candidate.workStyleTags.isNotEmpty) ...[
                      CommunityTagSection(
                        communityTags: candidate.communityTags,
                        workStyleTags: candidate.workStyleTags,
                      ),
                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 20),
                    ],

                    // === 신뢰도 뱃지 섹션 ===
                    if (candidate.earnedBadges.isNotEmpty) ...[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '신뢰도 뱃지',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          TrustBadgeList(
                            badges: candidate.earnedBadges,
                            compact: false,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 20),
                    ],

                    // === 리뷰 섹션 ===
                    if (candidate.reviews.isNotEmpty) ...[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                '후보자 리뷰',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.electricBlue.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${candidate.reviews.length}',
                                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                        color: AppColors.electricBlue,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ReviewCarouselWidget(
                            reviews: candidate.reviews.take(5).toList(),
                            reviewType: ReviewType.employerToSeeker,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 20),
                    ],

                    // 디파짓/근속보장 정보
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.aquaMint.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.aquaMint.withOpacity(0.3),
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.verified,
                                color: AppColors.aquaMint,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '근속보장 희망',
                                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                      color: AppColors.aquaMint,
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '이 후보자는 3개월 이상 근속을 희망하며,\n근속보장 상품에 동의했습니다.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 수락 시 비용 안내
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '수락 시 비용 안내',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    _buildCostRow(context, '월 급여', candidate.formattedSalary),
                    const SizedBox(height: 12),
                    if (candidate.wantsTenureBonus)
                      _buildCostRow(context, '근속보장금 (3개월)', '500,000원'),
                    if (candidate.wantsTenureBonus) const SizedBox(height: 12),
                    _buildCostRow(context, '플랫폼 수수료', _getPlatformFeeDisplay()),
                    const Divider(height: 32),
                    _buildCostRow(
                      context,
                      '총 예치 금액',
                      _calculateTotalCost(),
                      isTotal: true,
                    ),
                    if (candidate.wantsTenureBonus) ...[
                      const SizedBox(height: 8),
                      Text(
                        '* 근속보장금은 3개월 근속 완료 시 후보자에게 지급됩니다',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.grey600,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 수락 마감 시간
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.warning.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.warning.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.access_time,
                    color: AppColors.warning,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '수락 마감까지',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          '59분 30초',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: AppColors.warning,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // 버튼
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      _showRejectDialog(context);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                    ),
                    child: const Text('거절'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: GradientButton(
                    text: '수락하기',
                    onPressed: _showSignatureDialog,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),

      // 로딩 오버레이
      if (_isLoading)
        Container(
          color: Colors.black.withOpacity(0.7),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 그라디언트 서치 아이콘
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.electricBlue.withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.search,
                    size: 50,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),
                // 로딩 인디케이터
                SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.electricBlue,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // 로딩 메시지
                Text(
                  '조건에 맞는 후보자를\n찾고 있습니다',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  '잠시만 기다려 주세요...',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withOpacity(0.9),
                      ),
                ),
              ],
            ),
          ),
        ),
    ],
  ),
);
  }

  String _getPlatformFeeDisplay() {
    const tenureBonus = 500000;
    final platformFee = candidate.wantsTenureBonus
        ? (tenureBonus * 0.2).round()  // 근속보장금의 20%
        : 0;  // 근속보장 상품 미선택 시 플랫폼 수수료 없음
    return '${(platformFee / 10000).toStringAsFixed(0)}만원';
  }

  String _calculateTotalCost() {
    const tenureBonus = 500000;  // 근속보장금
    final platformFee = candidate.wantsTenureBonus
        ? (tenureBonus * 0.2).round()  // 근속보장금의 20%
        : 0;  // 근속보장 상품 미선택 시 플랫폼 수수료 없음

    final total = (candidate.wantsTenureBonus ? tenureBonus : 0) + platformFee;
    return '${(total / 10000).toStringAsFixed(0)}만원';
  }

  Widget _buildBadge(BuildContext context, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.electricBlue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.electricBlue,
              fontWeight: FontWeight.w500,
            ),
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.grey600),
        const SizedBox(width: 12),
        SizedBox(
          width: 70,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }

  Widget _buildCostRow(
    BuildContext context,
    String label,
    String amount, {
    bool isTotal = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isTotal
              ? Theme.of(context).textTheme.titleMedium
              : Theme.of(context).textTheme.bodyMedium,
        ),
        Text(
          amount,
          style: isTotal
              ? Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.electricBlue,
                    fontWeight: FontWeight.bold,
                  )
              : Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
        ),
      ],
    );
  }

  void _showRejectDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('매칭을 거절하시겠습니까?'),
        content: const Text('거절하면 다른 후보자를 다시 찾아야 합니다.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.go('/matching');
            },
            style: TextButton.styleFrom(
              foregroundColor: AppColors.error,
            ),
            child: const Text('거절'),
          ),
        ],
      ),
    );
  }
}
