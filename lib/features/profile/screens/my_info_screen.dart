import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/matching_preference_service.dart';
import '../../../models/matching_type.dart';

class MyInfoScreen extends StatelessWidget {
  const MyInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('내 정보'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // 사업장 정보 카드
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Text(
                            '서',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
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
                              '서울 스마일 치과의원',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(
                                  Icons.verified,
                                  size: 16,
                                  color: AppColors.aquaMint,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '인증 완료',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(color: AppColors.aquaMint),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.edit_outlined),
                        color: AppColors.grey600,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 16),
                  _buildInfoRow(context, '사업자번호', '123-45-67890'),
                  const SizedBox(height: 12),
                  _buildInfoRow(
                      context, '주소', '서울특별시 강남구 테헤란로 123'),
                  const SizedBox(height: 12),
                  _buildInfoRow(context, '대표자', '김원장'),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // 담당자 정보
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '담당자 정보',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      TextButton(
                        onPressed: () {},
                        child: const Text('수정'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildInfoRow(context, '이름', '김실장'),
                  const SizedBox(height: 12),
                  _buildInfoRow(context, '연락처', '010-1234-5678'),
                  const SizedBox(height: 12),
                  _buildInfoRow(context, '이메일', 'smile@dental.com'),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // 결제/정산 정보
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '결제/정산 정보',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      TextButton(
                        onPressed: () {},
                        child: const Text('관리'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.lightGrey,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.account_balance,
                          color: AppColors.electricBlue,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '국민은행',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              Text(
                                '123-456-789012',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: AppColors.grey600),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.aquaMint.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '인증됨',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: AppColors.aquaMint,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // 메뉴 리스트
          Card(
            child: Column(
              children: [
                _buildMenuItem(
                  context,
                  icon: Icons.swap_horiz,
                  title: '매칭 방식 변경',
                  onTap: () => _showMatchingTypeChangeDialog(context),
                ),
                const Divider(height: 1, indent: 56),
                _buildMenuItem(
                  context,
                  icon: Icons.receipt_long_outlined,
                  title: '결제 내역',
                  onTap: () {},
                ),
                const Divider(height: 1, indent: 56),
                _buildMenuItem(
                  context,
                  icon: Icons.notifications_outlined,
                  title: '알림 설정',
                  onTap: () {},
                ),
                const Divider(height: 1, indent: 56),
                _buildMenuItem(
                  context,
                  icon: Icons.help_outline,
                  title: '고객센터',
                  onTap: () {},
                ),
                const Divider(height: 1, indent: 56),
                _buildMenuItem(
                  context,
                  icon: Icons.description_outlined,
                  title: '이용약관',
                  onTap: () {},
                ),
                const Divider(height: 1, indent: 56),
                _buildMenuItem(
                  context,
                  icon: Icons.privacy_tip_outlined,
                  title: '개인정보처리방침',
                  onTap: () {},
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 로그아웃
          Card(
            child: _buildMenuItem(
              context,
              icon: Icons.logout,
              title: '로그아웃',
              textColor: AppColors.error,
              onTap: () {
                _showLogoutDialog(context);
              },
            ),
          ),

          const SizedBox(height: 32),

          // 앱 버전
          Center(
            child: Text(
              'WeHire 구인자 v1.0.0',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.grey400,
                  ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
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

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? textColor,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: textColor ?? AppColors.charcoalGrey,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: textColor ?? AppColors.charcoalGrey,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: textColor ?? AppColors.grey400,
      ),
      onTap: onTap,
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('로그아웃'),
        content: const Text('정말 로그아웃 하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: 로그아웃 처리
            },
            style: TextButton.styleFrom(
              foregroundColor: AppColors.error,
            ),
            child: const Text('로그아웃'),
          ),
        ],
      ),
    );
  }

  void _showMatchingTypeChangeDialog(BuildContext context) async {
    final service = MatchingPreferenceService.instance;
    final currentType = await service.getMatchingType();

    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text('매칭 방식 변경'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '현재: ${currentType.displayName}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.grey600,
                  ),
            ),
            const SizedBox(height: 20),
            // 바로 매칭형 선택
            _buildMatchingTypeOption(
              context,
              MatchingType.instant,
              currentType == MatchingType.instant,
              () async {
                await service.setMatchingType(MatchingType.instant);
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                  context.go('/matching');
                }
              },
            ),
            const SizedBox(height: 12),
            // 인터뷰형 선택
            _buildMatchingTypeOption(
              context,
              MatchingType.interview,
              currentType == MatchingType.interview,
              () async {
                await service.setMatchingType(MatchingType.interview);
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                  context.go('/matching');
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              '취소',
              style: TextStyle(color: AppColors.grey600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMatchingTypeOption(
    BuildContext context,
    MatchingType type,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.deepPurple.withAlpha(25)
              : AppColors.lightGrey,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.deepPurple : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              type == MatchingType.instant
                  ? Icons.flash_on
                  : Icons.list_alt,
              color: isSelected ? AppColors.deepPurple : AppColors.grey600,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    type.displayName,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ? AppColors.deepPurple
                              : AppColors.charcoalGrey,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    type == MatchingType.instant
                        ? '빠른 인재 매칭'
                        : 'ATS로 체계적인 채용관리',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.grey600,
                        ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: AppColors.deepPurple,
              ),
          ],
        ),
      ),
    );
  }
}
