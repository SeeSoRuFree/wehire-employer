import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  bool _isProcessing = false;
  bool _isComplete = false;

  void _processPayment() {
    setState(() {
      _isProcessing = true;
    });

    // 더미 결제 처리
    Future.delayed(const Duration(seconds: 2), () {
      setState(() {
        _isProcessing = false;
        _isComplete = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isComplete) {
      return _buildCompleteView(context);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('결제 안내'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 결제 요약
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '결제 상세',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 20),

                    // 후보자 정보
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.lightGrey,
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Text(
                              '김',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '김치위',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              '치과위생사 · 경력 5년',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),

                    const Divider(height: 32),

                    Text(
                      '월 급여',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: AppColors.grey600,
                          ),
                    ),
                    const SizedBox(height: 12),
                    _buildPaymentRow(context, '기본 급여', '2,800,000원'),
                    const SizedBox(height: 8),
                    _buildPaymentRow(
                      context,
                      '플랫폼 수수료 (20%)',
                      '560,000원',
                      valueColor: AppColors.error,
                    ),
                    const Divider(height: 24),
                    _buildPaymentRow(
                      context,
                      '월 지급액',
                      '3,360,000원',
                      isBold: true,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      '계약 보증금',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: AppColors.grey600,
                          ),
                    ),
                    const SizedBox(height: 12),
                    _buildPaymentRow(context, '근속보장금 (3개월)', '500,000원'),
                    const Divider(height: 32),
                    _buildPaymentRow(
                      context,
                      '오늘 결제 금액',
                      '500,000원',
                      isTotal: true,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // 플랫폼 수수료 안내
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.grey100,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.grey300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 20,
                        color: AppColors.grey600,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '플랫폼 수수료 안내',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: AppColors.grey700,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '• 월 급여의 20%가 플랫폼 이용 수수료로 부과됩니다\n'
                    '• 수수료는 매월 급여 지급 시 함께 결제됩니다\n'
                    '• 수수료에는 매칭, 계약 관리, 보상금 운영이 포함됩니다',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          height: 1.8,
                        ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // 계약 해지 안내
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange.withAlpha(25),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.orange.withAlpha(76),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.warning_amber_outlined,
                        color: Colors.orange,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '계약 해지 규정',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: Colors.orange,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '계약 해지 시 최소 4주 전 통보 필요',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '근로기준법에 따라 계약을 해지하려면 최소 4주 전에 상대방에게 통보해야 합니다.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.grey600,
                        ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // 에스크로 결제 안내
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.electricBlue.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        size: 20,
                        color: AppColors.electricBlue,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '에스크로 결제 안내',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: AppColors.electricBlue,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '• 결제 금액은 WeHire가 안전하게 보관합니다\n'
                    '• 근속 기간 완료 시 후보자에게 보상금이 지급됩니다\n'
                    '• 중도 퇴사 시 환불 정책이 적용됩니다',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          height: 1.8,
                        ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // 결제 수단 선택
            Text(
              '결제 수단',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),

            _buildPaymentMethodCard(
              context,
              icon: Icons.account_balance,
              title: '계좌이체',
              subtitle: '실시간 계좌이체',
              isSelected: true,
            ),
            _buildPaymentMethodCard(
              context,
              icon: Icons.credit_card,
              title: '신용/체크카드',
              subtitle: '일시불 결제',
              isSelected: false,
            ),

            const SizedBox(height: 32),

            // 동의 체크박스
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: true,
                  onChanged: (value) {},
                  activeColor: AppColors.electricBlue,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      '결제 내용을 확인하였으며, 전자계약 및 결제에 동의합니다.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // 결제 버튼
            GradientButton(
              text: '550,000원 결제하기',
              onPressed: _isProcessing ? null : _processPayment,
              isLoading: _isProcessing,
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildCompleteView(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),

              // 성공 아이콘
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  size: 60,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 32),

              Text(
                '계약이 완료되었습니다!',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),

              const SizedBox(height: 16),

              Text(
                '김치위 님과의 계약이 성사되었습니다.\n인력 관리 탭에서 확인하세요.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.grey600,
                    ),
              ),

              const SizedBox(height: 40),

              // 계약 정보 카드
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _buildContractInfoRow(context, '후보자', '김치위'),
                      const SizedBox(height: 12),
                      _buildContractInfoRow(context, '근무 시작일', '2024.12.09 (월)'),
                      const SizedBox(height: 12),
                      _buildContractInfoRow(context, '근속보장 기간', '3개월'),
                      const SizedBox(height: 12),
                      _buildContractInfoRow(context, '예치금액', '550,000원'),
                    ],
                  ),
                ),
              ),

              const Spacer(),

              GradientButton(
                text: '인력 관리로 이동',
                onPressed: () {
                  context.go('/staff');
                },
              ),

              const SizedBox(height: 12),

              TextButton(
                onPressed: () {
                  context.go('/matching');
                },
                child: const Text('매칭 화면으로'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentRow(
    BuildContext context,
    String label,
    String amount, {
    bool isTotal = false,
    bool isBold = false,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isTotal
              ? Theme.of(context).textTheme.titleMedium
              : Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.grey600,
                  ),
        ),
        Text(
          amount,
          style: isTotal
              ? Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.electricBlue,
                    fontWeight: FontWeight.bold,
                  )
              : Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
                    color: valueColor,
                  ),
        ),
      ],
    );
  }

  Widget _buildPaymentMethodCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isSelected,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? AppColors.electricBlue : Colors.transparent,
          width: 2,
        ),
      ),
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.electricBlue.withOpacity(0.1)
                : AppColors.lightGrey,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: isSelected ? AppColors.electricBlue : AppColors.grey600,
          ),
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: isSelected
            ? const Icon(
                Icons.check_circle,
                color: AppColors.electricBlue,
              )
            : const Icon(
                Icons.radio_button_off,
                color: AppColors.grey400,
              ),
      ),
    );
  }

  Widget _buildContractInfoRow(BuildContext context, String label, String value) {
    return Row(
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
    );
  }
}
