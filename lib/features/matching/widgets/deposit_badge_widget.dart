import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/deposit.dart';

/// 디파짓 뱃지 크기
enum DepositBadgeSize {
  large,  // 매칭 결과 화면용
  small,  // 카드/목록용
}

/// 디파짓 보증 뱃지 위젯
///
/// 구직자가 디파짓을 예치했음을 강조하여 표시하는 위젯
/// 노쇼 방지 보증금을 걸었다는 신뢰 신호를 제공
class DepositBadgeWidget extends StatelessWidget {
  final Deposit? deposit;
  final DepositBadgeSize size;
  final bool showAmount;  // 금액 표시 여부

  const DepositBadgeWidget({
    super.key,
    this.deposit,
    this.size = DepositBadgeSize.large,
    this.showAmount = true,
  });

  @override
  Widget build(BuildContext context) {
    // 디파짓이 없거나 paid 상태가 아니면 표시 안 함
    if (deposit == null || !deposit!.isPaid) {
      return const SizedBox.shrink();
    }

    return size == DepositBadgeSize.large
        ? _buildLargeBadge(context)
        : _buildSmallBadge(context);
  }

  /// 큰 뱃지 (매칭 결과 화면용)
  Widget _buildLargeBadge(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF00C897),  // AppColors.success
            Color(0xFF00A67E),  // 약간 어두운 success
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.success.withAlpha(60),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // 보안 아이콘
          const Icon(
            Icons.security,
            color: Colors.white,
            size: 24,
          ),
          const SizedBox(width: 12),

          // 텍스트 정보
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 제목
                Text(
                  '디파짓 보증 ✓',
                  style: GoogleFonts.notoSansKr(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                if (showAmount) ...[
                  const SizedBox(height: 2),
                  // 설명
                  Text(
                    '노쇼 방지 보증금 ${_formatAmount(deposit!.amount)} 예치',
                    style: GoogleFonts.notoSansKr(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withAlpha(230),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // 체크 아이콘
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(40),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.check,
              color: Colors.white,
              size: 16,
            ),
          ),
        ],
      ),
    );
  }

  /// 작은 뱃지 (카드/목록용)
  Widget _buildSmallBadge(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.success,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.success.withAlpha(40),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 보안 아이콘
          const Icon(
            Icons.security,
            color: Colors.white,
            size: 14,
          ),
          const SizedBox(width: 4),

          // 텍스트
          Text(
            '디파짓 ✓',
            style: GoogleFonts.notoSansKr(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  /// 금액 포맷팅 (예: 50,000원)
  String _formatAmount(int amount) {
    final formatted = amount.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
    return '$formatted원';
  }
}

/// 디파짓 정보 카드 (상세 정보 표시용)
class DepositInfoCard extends StatelessWidget {
  final Deposit deposit;

  const DepositInfoCard({
    super.key,
    required this.deposit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: deposit.isPaid ? AppColors.success : AppColors.grey300,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 헤더
          Row(
            children: [
              Icon(
                Icons.account_balance_wallet,
                color: deposit.isPaid ? AppColors.success : AppColors.grey600,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                '디파짓 정보',
                style: GoogleFonts.notoSansKr(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.charcoalGrey,
                ),
              ),
              const Spacer(),
              _buildStatusChip(deposit.status),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),

          // 상세 정보
          _buildInfoRow('금액', _formatAmount(deposit.amount)),
          const SizedBox(height: 8),
          _buildInfoRow('상태', deposit.status.displayName),
          if (deposit.paidAt != null) ...[
            const SizedBox(height: 8),
            _buildInfoRow('예치일', _formatDate(deposit.paidAt!)),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusChip(DepositStatus status) {
    Color color;
    switch (status) {
      case DepositStatus.pending:
        color = AppColors.warning;
        break;
      case DepositStatus.paid:
        color = AppColors.success;
        break;
      case DepositStatus.refunded:
        color = AppColors.electricBlue;
        break;
      case DepositStatus.forfeited:
        color = AppColors.error;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.displayName,
        style: GoogleFonts.notoSansKr(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.notoSansKr(
            fontSize: 13,
            color: AppColors.grey600,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.notoSansKr(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.charcoalGrey,
          ),
        ),
      ],
    );
  }

  String _formatAmount(int amount) {
    final formatted = amount.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
    return '$formatted원';
  }

  String _formatDate(DateTime date) {
    return '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}';
  }
}
