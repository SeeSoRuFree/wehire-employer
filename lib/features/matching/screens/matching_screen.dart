import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';

class MatchingScreen extends StatefulWidget {
  const MatchingScreen({super.key});

  @override
  State<MatchingScreen> createState() => _MatchingScreenState();
}

class _MatchingScreenState extends State<MatchingScreen> {
  // 매칭 조건 상태
  String _selectedRegion = '';
  String _selectedWorkType = '';
  int _salary = 0;
  String _selectedTenureBonus = '';
  bool _hasConditions = false;

  // 데모용 토글 (실패 시나리오)
  bool _demoFailureMode = false;

  final List<String> _regions = ['서울 강남', '서울 서초', '서울 송파', '서울 강동', '서울 마포'];
  final List<String> _workTypes = ['풀타임', '파트타임', '당일'];
  final List<Map<String, dynamic>> _tenureBonusOptions = [
    {'label': '3개월', 'amount': 500000},
    {'label': '6개월', 'amount': 1000000},
    {'label': '12개월', 'amount': 2000000},
  ];

  // 근무형태별 급여 범위
  Map<String, Map<String, dynamic>> get _salaryRanges => {
    '풀타임': {'min': 2000000, 'max': 5000000, 'unit': '월', 'divisions': 30},
    '파트타임': {'min': 1000000, 'max': 3000000, 'unit': '월', 'divisions': 20},
    '당일': {'min': 100000, 'max': 300000, 'unit': '일', 'divisions': 20},
  };

  void _showConditionBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildConditionSheet(),
    );
  }

  void _handleMatchingSearch() {
    if (!_hasConditions) {
      _showConditionBottomSheet();
      return;
    }

    if (_demoFailureMode) {
      // 실패 시나리오: 매칭 결과 없음
      _showNoMatchDialog();
    } else {
      // 성공 시나리오: 매칭 결과 화면으로 이동
      context.push('/match-result');
    }
  }

  void _showNoMatchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.grey400.withAlpha(51),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.search_off,
                size: 40,
                color: AppColors.grey600,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              '조건에 맞는 후보자가 없습니다',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              '조건을 조정하면 더 많은 후보자를\n만나볼 수 있어요',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.grey600,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.electricBlue.withAlpha(13),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '추천 조정 방법',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: AppColors.electricBlue,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 8),
                  _buildTipRow('급여 범위를 넓혀보세요'),
                  _buildTipRow('다른 지역도 고려해보세요'),
                  _buildTipRow('근무형태를 변경해보세요'),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('닫기'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showConditionBottomSheet();
            },
            child: const Text('조건 수정하기'),
          ),
        ],
      ),
    );
  }

  Widget _buildTipRow(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          const Icon(
            Icons.lightbulb_outline,
            size: 14,
            color: AppColors.electricBlue,
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  String get _salaryDisplayText {
    if (_salary == 0 || _selectedWorkType.isEmpty) return '0만원';
    final unit = _salaryRanges[_selectedWorkType]?['unit'] ?? '월';
    return '${(_salary / 10000).toInt()}만원/$unit';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('매칭'),
        automaticallyImplyLeading: false,
        actions: [
          // 데모용 토글 버튼
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: () {
                setState(() {
                  _demoFailureMode = !_demoFailureMode;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      _demoFailureMode ? '데모 모드: 매칭 실패' : '데모 모드: 매칭 성공',
                    ),
                    duration: const Duration(seconds: 1),
                    backgroundColor: _demoFailureMode
                        ? AppColors.error
                        : AppColors.aquaMint,
                  ),
                );
              },
              icon: Icon(
                _demoFailureMode ? Icons.error_outline : Icons.check_circle_outline,
                size: 18,
                color: _demoFailureMode ? AppColors.error : AppColors.aquaMint,
              ),
              label: Text(
                _demoFailureMode ? '실패' : '성공',
                style: TextStyle(
                  fontSize: 12,
                  color: _demoFailureMode ? AppColors.error : AppColors.aquaMint,
                ),
              ),
              style: TextButton.styleFrom(
                backgroundColor: (_demoFailureMode ? AppColors.error : AppColors.aquaMint).withAlpha(25),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 설명 카드
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.flash_on, color: Colors.white, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        '빠른 매칭',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '조건을 설정하면 즉시 1명의 후보자를 매칭해 드립니다.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withOpacity(0.9),
                        ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // 현재 조건 표시
            Text(
              '매칭 조건',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),

            if (_hasConditions) ...[
              _buildConditionCard(),
            ] else ...[
              _buildEmptyConditionCard(),
            ],

            const SizedBox(height: 32),

            // 매칭 찾기 버튼
            GradientButton(
              text: _hasConditions ? '매칭 찾기' : '조건 설정하기',
              onPressed: _handleMatchingSearch,
            ),

            if (!_hasConditions) ...[
              const SizedBox(height: 16),
              Center(
                child: Text(
                  '매칭 조건을 먼저 설정해주세요',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.grey600,
                      ),
                ),
              ),
            ],

            const SizedBox(height: 32),

            // 최근 매칭 히스토리 (더미)
            Text(
              '최근 매칭',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            _buildRecentMatchCard(
              name: '김치위',
              date: '2024.12.05',
              status: '근무중',
              statusColor: AppColors.aquaMint,
            ),
            _buildRecentMatchCard(
              name: '이간호',
              date: '2024.12.01',
              status: '계약완료',
              statusColor: AppColors.electricBlue,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConditionCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildConditionRow(Icons.location_on_outlined, '지역', _selectedRegion),
            const Divider(height: 24),
            _buildConditionRow(Icons.schedule_outlined, '근무형태', _selectedWorkType),
            const Divider(height: 24),
            _buildConditionRow(
              Icons.payments_outlined,
              '급여',
              _salaryDisplayText,
            ),
            if (_selectedWorkType != '당일') ...[
              const Divider(height: 24),
              _buildConditionRow(
                Icons.card_giftcard_outlined,
                '근속보장',
                _selectedTenureBonus.isEmpty ? '-' : _selectedTenureBonus,
              ),
            ],
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: _showConditionBottomSheet,
              child: const Text('조건 수정'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyConditionCard() {
    return Card(
      child: InkWell(
        onTap: _showConditionBottomSheet,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.lightGrey,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.add,
                  size: 32,
                  color: AppColors.electricBlue,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '조건을 설정해주세요',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.grey600,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                '급여, 지역, 근무형태 등을 설정하면\n조건에 맞는 후보자를 찾아드립니다',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConditionRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.electricBlue),
        const SizedBox(width: 12),
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.grey600,
              ),
        ),
        const Spacer(),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }

  Widget _buildRecentMatchCard({
    required String name,
    required String date,
    required String status,
    required Color statusColor,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.lightGrey,
          child: Text(
            name[0],
            style: const TextStyle(
              color: AppColors.charcoalGrey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(name),
        subtitle: Text(date),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            status,
            style: TextStyle(
              color: statusColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConditionSheet() {
    String tempRegion = _selectedRegion.isEmpty ? _regions[0] : _selectedRegion;
    String tempWorkType = _selectedWorkType.isEmpty ? _workTypes[0] : _selectedWorkType;
    int tempSalary = _salary == 0 ? 2500000 : _salary;
    int tempTenureBonusIndex = 0;

    return StatefulBuilder(
      builder: (context, setSheetState) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '매칭 조건 설정',
                      style: Theme.of(context).textTheme.titleLarge,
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
                      // 지역 선택
                      Text(
                        '근무 지역',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _regions.map((region) {
                          final isSelected = tempRegion == region;
                          return ChoiceChip(
                            label: Text(region),
                            selected: isSelected,
                            onSelected: (selected) {
                              setSheetState(() {
                                tempRegion = region;
                              });
                            },
                            selectedColor: AppColors.electricBlue.withOpacity(0.1),
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? AppColors.electricBlue
                                  : AppColors.charcoalGrey,
                              fontWeight:
                                  isSelected ? FontWeight.w600 : FontWeight.normal,
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 28),

                      // 근무 형태
                      Text(
                        '근무 형태',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: _workTypes.map((type) {
                          final isSelected = tempWorkType == type;
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: type != _workTypes.last ? 8 : 0,
                              ),
                              child: OutlinedButton(
                                onPressed: () {
                                  setSheetState(() {
                                    tempWorkType = type;
                                    // 근무형태 변경 시 급여를 해당 범위의 중간값으로 초기화
                                    final range = _salaryRanges[type]!;
                                    tempSalary = ((range['min'] as int) + (range['max'] as int)) ~/ 2;
                                  });
                                },
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: isSelected
                                      ? AppColors.electricBlue
                                      : Colors.white,
                                  foregroundColor: isSelected
                                      ? Colors.white
                                      : AppColors.charcoalGrey,
                                  side: BorderSide(
                                    color: isSelected
                                        ? AppColors.electricBlue
                                        : AppColors.grey400,
                                  ),
                                ),
                                child: Text(type),
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 28),

                      // 급여 (동적 범위)
                      () {
                        final range = _salaryRanges[tempWorkType]!;
                        final minSalary = range['min'] as int;
                        final maxSalary = range['max'] as int;
                        final unit = range['unit'] as String;
                        final divisions = range['divisions'] as int;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '급여 ($unit)',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${(tempSalary / 10000).toInt()}만원/$unit',
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                    color: AppColors.electricBlue,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            Slider(
                              value: tempSalary.toDouble().clamp(minSalary.toDouble(), maxSalary.toDouble()),
                              min: minSalary.toDouble(),
                              max: maxSalary.toDouble(),
                              divisions: divisions,
                              activeColor: AppColors.electricBlue,
                              onChanged: (value) {
                                setSheetState(() {
                                  tempSalary = value.toInt();
                                });
                              },
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${(minSalary / 10000).toInt()}만원',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                Text(
                                  '${(maxSalary / 10000).toInt()}만원',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ],
                        );
                      }(),

                      // 근속보장 상품 (당일 제외)
                      if (tempWorkType != '당일') ...[
                        const SizedBox(height: 28),

                        // 근속보장 상품 라벨
                        Row(
                          children: [
                            Text(
                              '근속보장 상품',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            if (tempWorkType == '파트타임') ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.grey400.withAlpha(50),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  '선택',
                                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                        color: AppColors.grey600,
                                      ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '선택하면 해당 기간 근속 시 보상금이 지급됩니다',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 12),
                        ...List.generate(_tenureBonusOptions.length, (index) {
                          final option = _tenureBonusOptions[index];
                          final isSelected = tempTenureBonusIndex == index;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: RadioListTile<int>(
                              value: index,
                              groupValue: tempTenureBonusIndex,
                              onChanged: (value) {
                                setSheetState(() {
                                  tempTenureBonusIndex = value!;
                                });
                              },
                              title: Text(option['label']),
                              subtitle: Text(
                                '보상금 ${(option['amount'] / 10000).toInt()}만원',
                                style: TextStyle(
                                  color: isSelected
                                      ? AppColors.electricBlue
                                      : AppColors.grey600,
                                ),
                              ),
                              activeColor: AppColors.electricBlue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: isSelected
                                      ? AppColors.electricBlue
                                      : AppColors.grey400,
                                ),
                              ),
                              tileColor: isSelected
                                  ? AppColors.electricBlue.withAlpha(13)
                                  : Colors.white,
                            ),
                          );
                        }),
                      ],
                    ],
                  ),
                ),
              ),

              // Bottom Button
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
                child: GradientButton(
                  text: '조건 저장',
                  onPressed: () {
                    setState(() {
                      _selectedRegion = tempRegion;
                      _selectedWorkType = tempWorkType;
                      _salary = tempSalary;
                      // 당일 근무는 근속보장 없음
                      _selectedTenureBonus = tempWorkType == '당일'
                          ? ''
                          : _tenureBonusOptions[tempTenureBonusIndex]['label'];
                      _hasConditions = true;
                    });
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
