import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../models/interview_request.dart';
import '../../widgets/interview/interview_request_card.dart';

/// 인터뷰 의뢰 관리 화면
class InterviewRequestsScreen extends StatefulWidget {
  const InterviewRequestsScreen({super.key});

  @override
  State<InterviewRequestsScreen> createState() =>
      _InterviewRequestsScreenState();
}

class _InterviewRequestsScreenState extends State<InterviewRequestsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<InterviewRequest> _requests = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadRequests();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadRequests() async {
    await Future.delayed(const Duration(milliseconds: 500));
    setState(() {
      _requests = mockInterviewRequests;
      _isLoading = false;
    });
  }

  List<InterviewRequest> get _activeRequests =>
      _requests.where((r) => r.status.isActive).toList();

  List<InterviewRequest> get _passedRequests =>
      _requests.where((r) => r.status == InterviewRequestStatus.passed).toList();

  List<InterviewRequest> get _completedRequests =>
      _requests.where((r) => r.status.isCompleted).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('인터뷰 의뢰 관리'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.deepPurple,
          unselectedLabelColor: AppColors.grey600,
          indicatorColor: AppColors.deepPurple,
          tabs: [
            Tab(text: '인터뷰 진행 중 (${_activeRequests.length})'),
            Tab(text: '인터뷰 완료 (${_completedRequests.length})'),
            Tab(text: '최종합격 (${_passedRequests.length})'),
          ],
        ),
      ),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: AppColors.deepPurple,
              ),
            )
          : TabBarView(
              controller: _tabController,
              children: [
                _buildRequestList(_activeRequests),
                _buildRequestList(_completedRequests),
                _buildRequestList(_passedRequests),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/matching/interview/search'),
        backgroundColor: AppColors.deepPurple,
        icon: const Icon(Icons.person_search, color: Colors.white),
        label: const Text(
          '인재 검색',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildRequestList(List<InterviewRequest> requests) {
    if (requests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 64,
              color: AppColors.grey400,
            ),
            const SizedBox(height: 16),
            Text(
              '해당하는 의뢰가 없습니다',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.grey600,
                  ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: requests.length,
      itemBuilder: (context, index) {
        final request = requests[index];
        return InterviewRequestCard(
          request: request,
          onTap: () => _showRequestActions(request),
        );
      },
    );
  }

  void _showRequestActions(InterviewRequest request) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 헤더
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Text(
                      request.candidate.nameInitial,
                      style: const TextStyle(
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
                        request.candidate.name,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      Text(
                        '${request.candidate.position} · ${request.candidate.experienceYears}년차',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.grey600,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // 액션 버튼들
            if (request.status == InterviewRequestStatus.pending) ...[
              _buildActionButton(
                context,
                '인터뷰 요청하기',
                Icons.send,
                AppColors.deepPurple,
                () {
                  Navigator.pop(context);
                  _showSuccessMessage('인터뷰 요청을 보냈습니다');
                },
              ),
              const SizedBox(height: 12),
              _buildActionButton(
                context,
                'DROP',
                Icons.close,
                AppColors.grey600,
                () {
                  Navigator.pop(context);
                },
              ),
            ] else if (request.status == InterviewRequestStatus.scheduled) ...[
              _buildActionButton(
                context,
                '일정 변경하기',
                Icons.edit_calendar,
                AppColors.warmOrange,
                () {
                  Navigator.pop(context);
                  _showSuccessMessage('일정 변경 기능 준비중');
                },
              ),
              const SizedBox(height: 12),
              _buildActionButton(
                context,
                '인터뷰 완료 처리',
                Icons.check_circle,
                Colors.green,
                () {
                  Navigator.pop(context);
                  _showSuccessMessage('인터뷰 완료로 처리되었습니다');
                },
              ),
            ] else if (request.status ==
                InterviewRequestStatus.interviewCompleted) ...[
              _buildActionButton(
                context,
                '합격 처리',
                Icons.celebration,
                Colors.green,
                () {
                  Navigator.pop(context);
                  _showSuccessMessage('합격 처리되었습니다!');
                },
              ),
              const SizedBox(height: 12),
              _buildActionButton(
                context,
                '불합격 처리',
                Icons.close,
                Colors.red,
                () {
                  Navigator.pop(context);
                  _showSuccessMessage('불합격 처리되었습니다');
                },
              ),
            ] else if (request.status == InterviewRequestStatus.passed) ...[
              _buildActionButton(
                context,
                '계약 진행하기',
                Icons.assignment,
                AppColors.deepPurple,
                () {
                  Navigator.pop(context);
                  context.push('/payment');
                },
              ),
            ],
            const SizedBox(height: 8),
            SafeArea(
              child: SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    '닫기',
                    style: TextStyle(color: AppColors.grey600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withAlpha(25),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withAlpha(76)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
