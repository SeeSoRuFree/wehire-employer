import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../models/candidate.dart';
import '../../widgets/interview/candidate_card_widget.dart';

/// 추천 인재 리스트 화면
class RecommendedListScreen extends StatefulWidget {
  const RecommendedListScreen({super.key});

  @override
  State<RecommendedListScreen> createState() => _RecommendedListScreenState();
}

class _RecommendedListScreenState extends State<RecommendedListScreen> {
  List<Candidate> _candidates = [];
  final Set<String> _selectedCandidateIds = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRecommendedCandidates();
  }

  Future<void> _loadRecommendedCandidates() async {
    await Future.delayed(const Duration(milliseconds: 500));
    setState(() {
      // 매칭 점수 높은 순으로 정렬된 추천 인재
      _candidates = List.from(mockCandidates)
        ..sort((a, b) => b.matchScore.compareTo(a.matchScore));
      _candidates = _candidates.take(5).toList();
      _isLoading = false;
    });
  }

  void _toggleSelection(Candidate candidate) {
    setState(() {
      if (_selectedCandidateIds.contains(candidate.id)) {
        _selectedCandidateIds.remove(candidate.id);
      } else {
        _selectedCandidateIds.add(candidate.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('추천 인재'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: AppColors.deepPurple,
              ),
            )
          : Column(
              children: [
                // 상단 안내
                Container(
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(51),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.auto_awesome,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'AI 맞춤 추천',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '병원 조건에 맞는 인재를 추천해드려요',
                              style: TextStyle(
                                color: Colors.white.withAlpha(204),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // 선택 현황
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Text(
                        '추천 인재 ${_candidates.length}명',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.grey600,
                            ),
                      ),
                      const Spacer(),
                      if (_selectedCandidateIds.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.warmOrange.withAlpha(25),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            '${_selectedCandidateIds.length}명 선택',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: AppColors.warmOrange,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // 후보자 리스트
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _candidates.length,
                    itemBuilder: (context, index) {
                      final candidate = _candidates[index];
                      final isSelected =
                          _selectedCandidateIds.contains(candidate.id);
                      return Stack(
                        children: [
                          CandidateCardWidget(
                            candidate: candidate,
                            isSelected: isSelected,
                            onTap: () => _toggleSelection(candidate),
                          ),
                          // 추천 뱃지
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.warmOrange,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.star,
                                    size: 12,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '#${index + 1}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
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
                child: GradientButton(
                  text: '인터뷰 의뢰 (${_selectedCandidateIds.length})',
                  onPressed: _submitInterviewRequest,
                ),
              ),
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
              '추천 인재 ${_selectedCandidateIds.length}명에게\n인터뷰 의뢰를 보냈습니다.',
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
                context.pop();
              },
              child: Text(
                '확인',
                style: TextStyle(color: AppColors.grey600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
