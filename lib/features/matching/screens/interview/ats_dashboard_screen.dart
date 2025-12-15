import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../models/interview_request.dart';
import '../../widgets/interview/interview_request_card.dart';

/// ATS 대시보드 화면
class AtsDashboardScreen extends StatefulWidget {
  const AtsDashboardScreen({super.key});

  @override
  State<AtsDashboardScreen> createState() => _AtsDashboardScreenState();
}

class _AtsDashboardScreenState extends State<AtsDashboardScreen> {
  List<InterviewRequest> _requests = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await Future.delayed(const Duration(milliseconds: 500));
    setState(() {
      _requests = mockInterviewRequests;
      _isLoading = false;
    });
  }

  int get _pendingCount =>
      _requests.where((r) => r.status == InterviewRequestStatus.pending).length;

  int get _scheduledCount =>
      _requests.where((r) => r.status == InterviewRequestStatus.scheduled).length;

  int get _completedCount =>
      _requests.where((r) => r.status.isCompleted).length;

  List<InterviewRequest> get _activeRequests =>
      _requests.where((r) => r.status.isActive).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('인재 채용 관리'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: () => context.push('/matching/interview/search'),
            icon: const Icon(Icons.search),
          ),
        ],
      ),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: AppColors.deepPurple,
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 통계 카드
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            context,
                            '검토 대기',
                            _pendingCount.toString(),
                            Icons.hourglass_empty,
                            Colors.orange,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            context,
                            '인터뷰 예정',
                            _scheduledCount.toString(),
                            Icons.event_available,
                            AppColors.warmOrange,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            context,
                            '채용 완료',
                            _completedCount.toString(),
                            Icons.check_circle,
                            Colors.green,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // 빠른 액션
                    Text(
                      '빠른 액션',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildActionCard(
                            context,
                            '인재 검색',
                            '조건에 맞는 인재 찾기',
                            Icons.person_search,
                            AppColors.deepPurple,
                            () => context.push('/matching/interview/search'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildActionCard(
                            context,
                            '추천 인재',
                            '맞춤 추천 인재 보기',
                            Icons.auto_awesome,
                            AppColors.warmOrange,
                            () => context.push('/matching/interview/recommended'),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // 진행중인 채용
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '진행중인 채용',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        TextButton(
                          onPressed: () =>
                              context.push('/matching/interview/requests'),
                          child: Text(
                            '전체보기',
                            style: TextStyle(color: AppColors.deepPurple),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_activeRequests.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: AppColors.lightGrey,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.inbox_outlined,
                                size: 48,
                                color: AppColors.grey400,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                '진행중인 채용이 없습니다',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: AppColors.grey600,
                                    ),
                              ),
                              const SizedBox(height: 12),
                              TextButton(
                                onPressed: () =>
                                    context.push('/matching/interview/search'),
                                child: const Text('인재 검색하기'),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ..._activeRequests.take(3).map((request) {
                        return InterviewRequestCard(
                          request: request,
                          onTap: () => _showRequestDetail(request),
                        );
                      }),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.grey600,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withAlpha(51)),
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
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withAlpha(25),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.grey600,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  void _showRequestDetail(InterviewRequest request) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${request.candidate.name} 상세 정보'),
        duration: const Duration(seconds: 1),
      ),
    );
  }
}
