import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../models/candidate.dart';
import '../../widgets/interview/candidate_card_widget.dart';
import '../../widgets/rejection_counter_widget.dart';
import '../../widgets/penalty_warning_dialog.dart';
import '../../../../core/services/rejection_service.dart';

/// 후보자 리스트 화면 (최대 10명)
class CandidateListScreen extends StatefulWidget {
  const CandidateListScreen({super.key});

  @override
  State<CandidateListScreen> createState() => _CandidateListScreenState();
}

class _CandidateListScreenState extends State<CandidateListScreen> {
  final GlobalKey<RejectionCounterWidgetState> _counterKey = GlobalKey();
  final RejectionService _rejectionService = RejectionService();
  static const String _userId = 'mock_employer_001';

  List<Candidate> _candidates = [];
  final Set<String> _selectedCandidateIds = {};
  bool _isLoading = true;

  static const int _maxSelections = 10;

  @override
  void initState() {
    super.initState();
    _loadCandidates();
  }

  Future<void> _loadCandidates() async {
    await Future.delayed(const Duration(milliseconds: 500));
    setState(() {
      _candidates = mockCandidates.take(_maxSelections).toList();
      _isLoading = false;
    });
  }

  void _toggleSelection(Candidate candidate) {
    setState(() {
      if (_selectedCandidateIds.contains(candidate.id)) {
        _selectedCandidateIds.remove(candidate.id);
      } else if (_selectedCandidateIds.length < _maxSelections) {
        _selectedCandidateIds.add(candidate.id);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('최대 $_maxSelections명까지 선택할 수 있습니다'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    });
  }

  /// 전체 선택 취소 (DROP) - 페널티 다이얼로그 포함
  Future<void> _handleDropAll() async {
    if (_selectedCandidateIds.isEmpty) return;

    // 선택된 후보자들의 이름 목록 생성
    final selectedCandidates = _candidates
        .where((c) => _selectedCandidateIds.contains(c.id))
        .toList();

    final count = selectedCandidates.length;

    // 1. 확인 다이얼로그 표시
    final (confirmed, reason) = await PenaltyWarningDialog.showRejectionConfirmation(
      context: context,
      userId: _userId,
      targetName: '$count명 후보자',
    );

    if (!confirmed) return;

    try {
      // 2. 각 후보자에 대해 거절 기록
      bool anyRestricted = false;
      for (final candidate in selectedCandidates) {
        final (record, isRestricted) = await _rejectionService.recordRejection(
          userId: _userId,
          matchId: 'interview_${candidate.id}_${DateTime.now().millisecondsSinceEpoch}',
          reason: reason,
          targetId: candidate.id,
          targetName: candidate.name,
        );

        if (isRestricted) {
          anyRestricted = true;
          break; // 제한 상태가 되면 더 이상 처리하지 않음
        }
      }

      // 3. 카운터 새로고침
      await _counterKey.currentState?.refresh();

      // 4. 제한 상태 알림
      if (anyRestricted && mounted) {
        await PenaltyWarningDialog.showPenaltyAppliedDialog(context);
      }

      // 5. 선택 초기화
      if (mounted) {
        setState(() {
          _selectedCandidateIds.clear();
        });
      }

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('거절 처리 중 오류가 발생했습니다: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('검색 결과'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => context.push('/matching/interview/requests'),
            icon: Icon(
              Icons.assignment_outlined,
              size: 20,
              color: AppColors.deepPurple,
            ),
            label: Text(
              '의뢰현황',
              style: TextStyle(color: AppColors.deepPurple),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: AppColors.deepPurple,
              ),
            )
          : _candidates.isEmpty
              ? _buildEmptyState()
              : Column(
                  children: [
                    // 상단 안내
                    Container(
                      padding: const EdgeInsets.all(16),
                      color: AppColors.deepPurple.withAlpha(25),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 20,
                            color: AppColors.deepPurple,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '인터뷰하고 싶은 인재를 선택하세요 (최대 $_maxSelections명)',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: AppColors.deepPurple,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 거절 카운터
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      child: RejectionCounterWidget(
                        key: _counterKey,
                        userId: _userId,
                      ),
                    ),

                    const Divider(height: 1),

                    // 선택 현황
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Text(
                            '검색결과 ${_candidates.length}명',
                            style:
                                Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: AppColors.grey600,
                                    ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _selectedCandidateIds.isNotEmpty
                                  ? AppColors.warmOrange.withAlpha(25)
                                  : AppColors.lightGrey,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              '${_selectedCandidateIds.length}명 선택',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: _selectedCandidateIds.isNotEmpty
                                        ? AppColors.warmOrange
                                        : AppColors.grey600,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 후보자 리스트
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: _candidates.length,
                        itemBuilder: (context, index) {
                          final candidate = _candidates[index];
                          final isSelected =
                              _selectedCandidateIds.contains(candidate.id);
                          return CandidateCardWidget(
                            candidate: candidate,
                            isSelected: isSelected,
                            onTap: () => _toggleSelection(candidate),
                          );
                        },
                      ),
                    ),
                  ],
                ),
      bottomNavigationBar: _selectedCandidateIds.isEmpty
          ? null
          : Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(13),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    // DROP 버튼
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _handleDropAll,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: BorderSide(color: AppColors.grey400),
                        ),
                        child: Text(
                          'DROP',
                          style: TextStyle(
                            color: AppColors.grey600,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // 인터뷰 의뢰 버튼
                    Expanded(
                      flex: 2,
                      child: GradientButton(
                        text: '인터뷰 의뢰 (${_selectedCandidateIds.length})',
                        onPressed: _submitInterviewRequest,
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.person_search,
              size: 50,
              color: Colors.grey[400],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            '조건에 맞는 인재가 없어요',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '검색 조건을 변경해보세요',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton(
            onPressed: () => context.pop(),
            child: const Text('조건 변경하기'),
          ),
        ],
      ),
    );
  }

  void _submitInterviewRequest() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check,
                color: Colors.white,
                size: 40,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              '인터뷰 의뢰 완료!',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              '${_selectedCandidateIds.length}명에게 인터뷰 의뢰를 보냈습니다.\n수락 여부는 의뢰현황에서 확인하세요.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.grey600,
                    height: 1.5,
                  ),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: GradientButton(
              text: '의뢰 현황 보기',
              onPressed: () {
                Navigator.pop(context);
                context.go('/matching/interview/requests');
              },
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  _selectedCandidateIds.clear();
                });
              },
              child: Text(
                '계속 검색하기',
                style: TextStyle(color: AppColors.grey600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
