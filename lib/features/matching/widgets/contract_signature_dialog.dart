import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class ContractSignatureDialog extends StatefulWidget {
  final VoidCallback onComplete;
  final String contractTitle;
  final String candidateName;
  final String startDate;

  const ContractSignatureDialog({
    super.key,
    required this.onComplete,
    this.contractTitle = '근로계약서',
    this.candidateName = '김치위',
    this.startDate = '2024.12.09',
  });

  @override
  State<ContractSignatureDialog> createState() => _ContractSignatureDialogState();
}

class _ContractSignatureDialogState extends State<ContractSignatureDialog> {
  final List<Offset?> _signaturePoints = [];
  bool _hasSignature = false;
  bool _isAgreed = false;

  void _clearSignature() {
    setState(() {
      _signaturePoints.clear();
      _hasSignature = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 헤더
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.description,
                    color: Colors.white,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '전자계약 서명',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        Text(
                          widget.contractTitle,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.white.withAlpha(204),
                              ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),

            // 계약 내용 요약
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 계약 정보 요약
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.lightGrey,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '계약 요약',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 12),
                          _buildSummaryRow(context, '후보자', widget.candidateName),
                          const SizedBox(height: 8),
                          _buildSummaryRow(context, '근무 시작일', widget.startDate),
                          const SizedBox(height: 8),
                          _buildSummaryRow(context, '근무 형태', '풀타임'),
                          const SizedBox(height: 8),
                          _buildSummaryRow(context, '월 급여', '280만원'),
                          const SizedBox(height: 8),
                          _buildSummaryRow(context, '근속 목표', '3개월'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // 계약 조항
                    Text(
                      '주요 계약 조항',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    _buildContractClause(
                      context,
                      '1. 근무 조건',
                      '본 계약에 명시된 근무 조건에 따라 직원이 성실히 업무를 수행합니다.',
                    ),
                    _buildContractClause(
                      context,
                      '2. 급여 지급',
                      '급여는 매월 말일에 지급하며, 4대 보험을 적용합니다.',
                    ),
                    _buildContractClause(
                      context,
                      '3. 근속보장 및 에스크로',
                      '근속보장금 50만원은 WeHire에 예치되며, 3개월 근속 완료 시 후보자에게 지급됩니다.',
                    ),
                    _buildContractClause(
                      context,
                      '4. 계약 해지',
                      '부득이한 사유로 계약을 해지할 경우, 최소 2주 전 통보해야 합니다.',
                    ),

                    const SizedBox(height: 20),

                    // 비용 안내
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.aquaMint.withAlpha(25),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.aquaMint.withAlpha(76),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.payments,
                                color: AppColors.aquaMint,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '결제 예정 금액',
                                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                      color: AppColors.aquaMint,
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _buildCostRow(context, '근속보장금', '500,000원'),
                          const SizedBox(height: 4),
                          _buildCostRow(context, '플랫폼 수수료', '100,000원'),
                          const Divider(height: 16),
                          _buildCostRow(context, '총 예치금액', '600,000원', isTotal: true),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // 서명 영역
                    Text(
                      '서명',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '아래 영역에 서명해주세요',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.grey600,
                          ),
                    ),
                    const SizedBox(height: 12),

                    // 서명 패드
                    SizedBox(
                      height: 150,
                      child: Stack(
                        children: [
                          // 서명 패드 배경
                          if (!_hasSignature)
                            Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.draw,
                                    size: 32,
                                    color: AppColors.grey400,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '여기에 서명하세요',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: AppColors.grey400,
                                        ),
                                  ),
                                ],
                              ),
                            ),

                          // 서명 캔버스
                          MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: Listener(
                              behavior: HitTestBehavior.opaque,
                              onPointerDown: (details) {
                                setState(() {
                                  _signaturePoints.add(details.localPosition);
                                  _hasSignature = true;
                                });
                              },
                              onPointerMove: (details) {
                                setState(() {
                                  _signaturePoints.add(details.localPosition);
                                });
                              },
                              onPointerUp: (details) {
                                setState(() {
                                  _signaturePoints.add(null);
                                });
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(11),
                                  border: Border.all(
                                    color: _hasSignature ? AppColors.electricBlue : AppColors.grey400,
                                    width: _hasSignature ? 2 : 1,
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: CustomPaint(
                                    painter: SignaturePainter(_signaturePoints),
                                    size: Size.infinite,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // 지우기 버튼
                          if (_hasSignature)
                            Positioned(
                              top: 8,
                              right: 8,
                              child: GestureDetector(
                                onTap: _clearSignature,
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: AppColors.grey400.withAlpha(50),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.refresh,
                                    size: 18,
                                    color: AppColors.grey600,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // 동의 체크박스
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _isAgreed = !_isAgreed;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _isAgreed
                              ? AppColors.electricBlue.withAlpha(13)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _isAgreed ? AppColors.electricBlue : AppColors.grey400,
                          ),
                        ),
                        child: Row(
                          children: [
                            Checkbox(
                              value: _isAgreed,
                              onChanged: (value) {
                                setState(() {
                                  _isAgreed = value ?? false;
                                });
                              },
                              activeColor: AppColors.electricBlue,
                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '위 계약 내용 및 결제 예정 금액을 모두 확인하였으며, 전자서명에 동의합니다.',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 하단 버튼
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: AppColors.grey400.withAlpha(50)),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('취소'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: GradientButton(
                      text: '서명 완료',
                      onPressed: (_hasSignature && _isAgreed)
                          ? () {
                              Navigator.pop(context);
                              widget.onComplete();
                            }
                          : null,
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

  Widget _buildSummaryRow(BuildContext context, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.grey600,
              ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
      ],
    );
  }

  Widget _buildContractClause(BuildContext context, String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            content,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.grey600,
                  height: 1.5,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildCostRow(BuildContext context, String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isTotal
              ? Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)
              : Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.grey600),
        ),
        Text(
          value,
          style: isTotal
              ? Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.aquaMint,
                    fontWeight: FontWeight.bold,
                  )
              : Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}

class SignaturePainter extends CustomPainter {
  final List<Offset?> points;

  SignaturePainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.charcoalGrey
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 3.0;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, paint);
      }
    }
  }

  @override
  bool shouldRepaint(SignaturePainter oldDelegate) {
    return true;  // 항상 다시 그림 - 서명은 실시간으로 보여야 함
  }
}
