import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';

/// 후보자 검색 화면
class CandidateSearchScreen extends StatefulWidget {
  const CandidateSearchScreen({super.key});

  @override
  State<CandidateSearchScreen> createState() => _CandidateSearchScreenState();
}

class _CandidateSearchScreenState extends State<CandidateSearchScreen> {
  String? _selectedPosition;
  RangeValues _experienceRange = const RangeValues(0, 10);
  RangeValues _salaryRange = const RangeValues(200, 400);
  final List<String> _selectedWorkTypes = [];
  final List<String> _selectedCertifications = [];

  final List<String> _positions = [
    '치과위생사',
    '치과조무사',
    '간호사',
    '간호조무사',
    '물리치료사',
  ];

  final List<String> _workTypes = [
    '풀타임',
    '파트타임',
    '당일',
  ];

  final List<String> _certifications = [
    '치과위생사 면허',
    '방사선 안전교육',
    'BLS 자격증',
    '임플란트 전문교육',
    '교정 전문교육',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('인재 검색'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          TextButton(
            onPressed: _resetFilters,
            child: Text(
              '초기화',
              style: TextStyle(color: AppColors.grey600),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 포지션 선택
            _buildSectionTitle('포지션'),
            const SizedBox(height: 12),
            _buildChipSelector(
              items: _positions,
              selectedItem: _selectedPosition,
              onSelected: (position) {
                setState(() {
                  _selectedPosition =
                      position == _selectedPosition ? null : position;
                });
              },
            ),

            const SizedBox(height: 24),

            // 경력 범위
            _buildSectionTitle(
                '경력 (${_experienceRange.start.toInt()}년 ~ ${_experienceRange.end.toInt()}년)'),
            const SizedBox(height: 12),
            RangeSlider(
              values: _experienceRange,
              min: 0,
              max: 15,
              divisions: 15,
              activeColor: AppColors.deepPurple,
              inactiveColor: Colors.grey[200]!,
              labels: RangeLabels(
                '${_experienceRange.start.toInt()}년',
                '${_experienceRange.end.toInt()}년',
              ),
              onChanged: (values) {
                setState(() {
                  _experienceRange = values;
                });
              },
            ),

            const SizedBox(height: 24),

            // 희망 급여 범위
            _buildSectionTitle(
                '희망 급여 (${_salaryRange.start.toInt()}만원 ~ ${_salaryRange.end.toInt()}만원)'),
            const SizedBox(height: 12),
            RangeSlider(
              values: _salaryRange,
              min: 150,
              max: 500,
              divisions: 35,
              activeColor: AppColors.deepPurple,
              inactiveColor: Colors.grey[200]!,
              labels: RangeLabels(
                '${_salaryRange.start.toInt()}만원',
                '${_salaryRange.end.toInt()}만원',
              ),
              onChanged: (values) {
                setState(() {
                  _salaryRange = values;
                });
              },
            ),

            const SizedBox(height: 24),

            // 근무형태
            _buildSectionTitle('희망 근무형태'),
            const SizedBox(height: 12),
            _buildMultiChipSelector(
              items: _workTypes,
              selectedItems: _selectedWorkTypes,
              onSelected: (workType) {
                setState(() {
                  if (_selectedWorkTypes.contains(workType)) {
                    _selectedWorkTypes.remove(workType);
                  } else {
                    _selectedWorkTypes.add(workType);
                  }
                });
              },
            ),

            const SizedBox(height: 24),

            // 자격증
            _buildSectionTitle('보유 자격증'),
            const SizedBox(height: 12),
            _buildMultiChipSelector(
              items: _certifications,
              selectedItems: _selectedCertifications,
              onSelected: (cert) {
                setState(() {
                  if (_selectedCertifications.contains(cert)) {
                    _selectedCertifications.remove(cert);
                  } else {
                    _selectedCertifications.add(cert);
                  }
                });
              },
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
      bottomNavigationBar: Container(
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
            text: '인재 검색하기',
            onPressed: _searchCandidates,
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
    );
  }

  Widget _buildChipSelector({
    required List<String> items,
    required String? selectedItem,
    required Function(String) onSelected,
  }) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items.map((item) {
        final isSelected = item == selectedItem;
        return GestureDetector(
          onTap: () => onSelected(item),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.deepPurple
                  : AppColors.deepPurple.withAlpha(25),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected
                    ? AppColors.deepPurple
                    : AppColors.deepPurple.withAlpha(51),
              ),
            ),
            child: Text(
              item,
              style: TextStyle(
                color: isSelected ? Colors.white : AppColors.deepPurple,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMultiChipSelector({
    required List<String> items,
    required List<String> selectedItems,
    required Function(String) onSelected,
  }) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items.map((item) {
        final isSelected = selectedItems.contains(item);
        return GestureDetector(
          onTap: () => onSelected(item),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.deepPurple
                  : AppColors.deepPurple.withAlpha(25),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected
                    ? AppColors.deepPurple
                    : AppColors.deepPurple.withAlpha(51),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isSelected) ...[
                  const Icon(
                    Icons.check,
                    size: 16,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 4),
                ],
                Text(
                  item,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.deepPurple,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  void _resetFilters() {
    setState(() {
      _selectedPosition = null;
      _experienceRange = const RangeValues(0, 10);
      _salaryRange = const RangeValues(200, 400);
      _selectedWorkTypes.clear();
      _selectedCertifications.clear();
    });
  }

  void _searchCandidates() {
    context.push('/matching/interview/candidates');
  }
}
