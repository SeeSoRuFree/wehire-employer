import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class StaffListScreen extends StatefulWidget {
  const StaffListScreen({super.key});

  @override
  State<StaffListScreen> createState() => _StaffListScreenState();
}

class _StaffListScreenState extends State<StaffListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('인력 관리'),
        automaticallyImplyLeading: false,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '인력관리'),
            Tab(text: '리뷰관리'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // 인력관리 탭
          _buildStaffTab(),
          // 리뷰관리 탭
          _buildReviewTab(),
        ],
      ),
    );
  }

  // 인력관리 탭 콘텐츠
  Widget _buildStaffTab() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
          // 요약 카드
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryItem(context, '근무중', '2', AppColors.aquaMint),
                Container(
                  width: 1,
                  height: 40,
                  color: AppColors.lightGrey,
                ),
                _buildSummaryItem(context, '계약완료', '1', AppColors.electricBlue),
                Container(
                  width: 1,
                  height: 40,
                  color: AppColors.lightGrey,
                ),
                _buildSummaryItem(context, '종료', '3', AppColors.grey400),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // 필터 칩
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip(context, '전체', true),
                const SizedBox(width: 8),
                _buildFilterChip(context, '근무중', false),
                const SizedBox(width: 8),
                _buildFilterChip(context, '계약완료', false),
                const SizedBox(width: 8),
                _buildFilterChip(context, '종료', false),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 인력 리스트
          _buildStaffCard(
            context,
            name: '김치위',
            role: '치과위생사',
            status: '근무중',
            statusColor: AppColors.aquaMint,
            startDate: '2024.12.09',
            tenureGoal: '3개월',
            tenureProgress: 0.1,
            paymentAmount: '500,000원',
          ),
          _buildStaffCard(
            context,
            name: '이간호',
            role: '간호사',
            status: '근무중',
            statusColor: AppColors.aquaMint,
            startDate: '2024.11.15',
            tenureGoal: '6개월',
            tenureProgress: 0.35,
            paymentAmount: '1,000,000원',
          ),
          _buildStaffCard(
            context,
            name: '박치위',
            role: '치과위생사',
            status: '계약완료',
            statusColor: AppColors.electricBlue,
            startDate: '2024.12.01',
            tenureGoal: '3개월',
            tenureProgress: 0.05,
            paymentAmount: '500,000원',
          ),
          _buildStaffCard(
            context,
            name: '최치위',
            role: '치과위생사',
            status: '종료',
            statusColor: AppColors.grey400,
            startDate: '2024.09.01',
            tenureGoal: '3개월',
            tenureProgress: 1.0,
            paymentAmount: '500,000원',
            isCompleted: true,
          ),
        ],
      );
  }

  // 리뷰관리 탭 콘텐츠
  Widget _buildReviewTab() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.rate_review_outlined,
              size: 64,
              color: AppColors.grey400,
            ),
            const SizedBox(height: 20),
            Text(
              '리뷰 관리 기능은 준비 중입니다',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.grey600,
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              '곧 구직자 리뷰를 조회하고 작성할 수 있습니다',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.grey500,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(
    BuildContext context,
    String label,
    String count,
    Color color,
  ) {
    return Column(
      children: [
        Text(
          count,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildFilterChip(BuildContext context, String label, bool isSelected) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (value) {},
      selectedColor: AppColors.electricBlue.withOpacity(0.1),
      checkmarkColor: AppColors.electricBlue,
      labelStyle: TextStyle(
        color: isSelected ? AppColors.electricBlue : AppColors.charcoalGrey,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }

  Widget _buildStaffCard(
    BuildContext context, {
    required String name,
    required String role,
    required String status,
    required Color statusColor,
    required String startDate,
    required String tenureGoal,
    required double tenureProgress,
    required String paymentAmount,
    bool isCompleted = false,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          _showStaffDetailSheet(context, name, role, status, statusColor,
              startDate, tenureGoal, tenureProgress, paymentAmount, isCompleted);
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  // 아바타
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.lightGrey,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        name[0],
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.charcoalGrey,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // 정보
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              name,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                status,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: statusColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$role · 시작일 $startDate',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),

                  // 화살표
                  const Icon(
                    Icons.chevron_right,
                    color: AppColors.grey400,
                  ),
                ],
              ),

              if (!isCompleted) ...[
                const SizedBox(height: 16),

                // 근속 진행률
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '근속 진행률 ($tenureGoal)',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          '${(tenureProgress * 100).toInt()}%',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.electricBlue,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: tenureProgress,
                        backgroundColor: AppColors.lightGrey,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.electricBlue,
                        ),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 12),

              // 지급 예정 금액
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.lightGrey,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isCompleted ? '지급 완료' : '지급 예정',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      paymentAmount,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: isCompleted
                                ? AppColors.grey600
                                : AppColors.electricBlue,
                          ),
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

  void _showStaffDetailSheet(
    BuildContext context,
    String name,
    String role,
    String status,
    Color statusColor,
    String startDate,
    String tenureGoal,
    double tenureProgress,
    String paymentAmount,
    bool isCompleted,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            // Handle
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.grey400,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.lightGrey,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        name[0],
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              name,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                status,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: statusColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          role,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppColors.grey600,
                              ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailRow(context, '시작일', startDate),
                    _buildDetailRow(context, '근속 목표', tenureGoal),
                    _buildDetailRow(context, '예치금액', paymentAmount),
                    _buildDetailRow(
                      context,
                      '예상 지급일',
                      isCompleted ? '지급 완료' : '2025.03.09',
                    ),

                    const SizedBox(height: 24),

                    if (!isCompleted) ...[
                      // 근속 진행률 상세
                      Text(
                        '근속 진행률',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: tenureProgress,
                          backgroundColor: AppColors.lightGrey,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.electricBlue,
                          ),
                          minHeight: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '0일',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          Text(
                            '${(tenureProgress * 100).toInt()}% 달성',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: AppColors.electricBlue,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          Text(
                            '90일',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Bottom Buttons
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {},
                      child: const Text('계약서 보기'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {},
                      child: const Text('연락하기'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.grey600,
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
