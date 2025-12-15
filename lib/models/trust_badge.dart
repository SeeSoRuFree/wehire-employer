import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

/// 신뢰도 뱃지 타입 (20개)
enum BadgeType {
  // === 구직자용 (12개) ===

  // 성실성 지표 (Reliability - 4개)
  noShowZero,          // 노쇼 제로
  perfectAttendance,   // 완벽 출석
  highRematchRate,     // 높은 재매칭률
  earlyBird,           // 조기 출근

  // 경력/전문성 지표 (Professional - 4개)
  careerVerified,      // 경력 인증
  multiCertified,      // 다수 자격증
  veteran,             // 베테랑
  specialist,          // 전문 분야

  // 평판 지표 (Reputation - 4개)
  highRating,          // 높은 평점
  manyRecommendations, // 추천 다수
  longTermWorker,      // 장기 근속
  fastResponder,       // 신속 응답

  // === 구인자용 (8개) ===

  // 지불 신뢰도 (Payment Trust - 3개)
  onTimePayment,       // 정시 지급
  bonusProvider,       // 추가 보상
  highWageProvider,    // 높은 시급

  // 근무 환경 (Work Environment - 3개)
  longTermEmployer,    // 장기 고용
  lowTurnover,         // 낮은 이직률
  highRenewalRate,     // 높은 재계약률

  // 신뢰성 (Trustworthiness - 2개)
  businessVerified,    // 사업자 인증
  excellentWorkplace,  // 우수 사업장
}

/// 신뢰도 뱃지 카테고리
enum BadgeCategory {
  reliability,    // 성실성
  professional,   // 전문성
  reputation,     // 평판
  payment,        // 지불 신뢰도
  environment,    // 근무 환경
  trustworthy,    // 신뢰성
}

/// 신뢰도 뱃지 모델
class TrustBadge {
  final BadgeType type;
  final String label;           // 짧은 라벨 (예: "노쇼 제로")
  final String description;     // 상세 설명
  final IconData icon;
  final Color color;
  final BadgeCategory category;
  final bool isHighlighted;     // 강조 표시 여부
  final int priority;           // 우선순위 (낮을수록 높은 우선순위)

  const TrustBadge({
    required this.type,
    required this.label,
    required this.description,
    required this.icon,
    required this.color,
    required this.category,
    this.isHighlighted = false,
    this.priority = 99,
  });

  /// 뱃지 타입별 정의 (Factory)
  static TrustBadge fromType(BadgeType type) {
    switch (type) {
      // === 성실성 지표 ===
      case BadgeType.noShowZero:
        return const TrustBadge(
          type: BadgeType.noShowZero,
          label: '노쇼 제로',
          description: '노쇼 이력이 전혀 없는 신뢰할 수 있는 인재',
          icon: Icons.check_circle,
          color: AppColors.success,
          category: BadgeCategory.reliability,
          isHighlighted: true,
          priority: 1,
        );

      case BadgeType.perfectAttendance:
        return const TrustBadge(
          type: BadgeType.perfectAttendance,
          label: '완벽 출석',
          description: '계약 완료율 100% 달성',
          icon: Icons.stars,
          color: Color(0xFFFFA000),  // amber
          category: BadgeCategory.reliability,
          isHighlighted: true,
          priority: 2,
        );

      case BadgeType.highRematchRate:
        return const TrustBadge(
          type: BadgeType.highRematchRate,
          label: '재매칭 85%',
          description: '높은 재매칭률로 입증된 실력',
          icon: Icons.favorite,
          color: AppColors.error,
          category: BadgeCategory.reliability,
          priority: 3,
        );

      case BadgeType.earlyBird:
        return const TrustBadge(
          type: BadgeType.earlyBird,
          label: '일찍 도착',
          description: '평균 10분 이상 조기 출근',
          icon: Icons.access_time,
          color: AppColors.deepPurple,
          category: BadgeCategory.reliability,
          priority: 4,
        );

      // === 경력/전문성 지표 ===
      case BadgeType.careerVerified:
        return const TrustBadge(
          type: BadgeType.careerVerified,
          label: '경력 인증',
          description: '5년 이상 경력 인증 완료',
          icon: Icons.verified_user,
          color: AppColors.electricBlue,
          category: BadgeCategory.professional,
          isHighlighted: true,
          priority: 5,
        );

      case BadgeType.multiCertified:
        return const TrustBadge(
          type: BadgeType.multiCertified,
          label: '자격증 3개+',
          description: '다수의 전문 자격증 보유',
          icon: Icons.workspace_premium,
          color: AppColors.warmOrange,
          category: BadgeCategory.professional,
          priority: 6,
        );

      case BadgeType.veteran:
        return const TrustBadge(
          type: BadgeType.veteran,
          label: '베테랑',
          description: '10년 이상의 풍부한 경험',
          icon: Icons.military_tech,
          color: AppColors.charcoalGrey,
          category: BadgeCategory.professional,
          isHighlighted: true,
          priority: 7,
        );

      case BadgeType.specialist:
        return const TrustBadge(
          type: BadgeType.specialist,
          label: '전문가',
          description: '특정 분야 70% 이상 경력',
          icon: Icons.school,
          color: AppColors.deepPurple,
          category: BadgeCategory.professional,
          priority: 8,
        );

      // === 평판 지표 ===
      case BadgeType.highRating:
        return const TrustBadge(
          type: BadgeType.highRating,
          label: '★ 4.8',
          description: '평균 평점 4.5 이상',
          icon: Icons.star,
          color: Color(0xFFFFA000),  // amber
          category: BadgeCategory.reputation,
          isHighlighted: true,
          priority: 9,
        );

      case BadgeType.manyRecommendations:
        return const TrustBadge(
          type: BadgeType.manyRecommendations,
          label: '추천 20+',
          description: '많은 구인자가 추천',
          icon: Icons.thumb_up,
          color: AppColors.success,
          category: BadgeCategory.reputation,
          priority: 10,
        );

      case BadgeType.longTermWorker:
        return const TrustBadge(
          type: BadgeType.longTermWorker,
          label: '장기 근속',
          description: '평균 근속 6개월 이상',
          icon: Icons.calendar_today,
          color: AppColors.aquaMint,
          category: BadgeCategory.reputation,
          priority: 11,
        );

      case BadgeType.fastResponder:
        return const TrustBadge(
          type: BadgeType.fastResponder,
          label: '빠른 응답',
          description: '평균 응답 시간 1시간 이내',
          icon: Icons.flash_on,
          color: AppColors.warning,
          category: BadgeCategory.reputation,
          priority: 12,
        );

      // === 구인자용: 지불 신뢰도 ===
      case BadgeType.onTimePayment:
        return const TrustBadge(
          type: BadgeType.onTimePayment,
          label: '정시 지급',
          description: '급여 지급 지연 이력 0회',
          icon: Icons.payment,
          color: AppColors.success,
          category: BadgeCategory.payment,
          isHighlighted: true,
          priority: 1,
        );

      case BadgeType.bonusProvider:
        return const TrustBadge(
          type: BadgeType.bonusProvider,
          label: '보너스 제공',
          description: '근속보너스 제공 비율 80% 이상',
          icon: Icons.card_giftcard,
          color: AppColors.warmOrange,
          category: BadgeCategory.payment,
          priority: 2,
        );

      case BadgeType.highWageProvider:
        return const TrustBadge(
          type: BadgeType.highWageProvider,
          label: '평균 이상 시급',
          description: '지역 평균보다 20% 이상',
          icon: Icons.trending_up,
          color: AppColors.success,
          category: BadgeCategory.payment,
          priority: 3,
        );

      // === 구인자용: 근무 환경 ===
      case BadgeType.longTermEmployer:
        return const TrustBadge(
          type: BadgeType.longTermEmployer,
          label: '안정적 근무처',
          description: '평균 직원 근속 1년 이상',
          icon: Icons.group,
          color: AppColors.deepPurple,
          category: BadgeCategory.environment,
          isHighlighted: true,
          priority: 4,
        );

      case BadgeType.lowTurnover:
        return const TrustBadge(
          type: BadgeType.lowTurnover,
          label: '낮은 이직률',
          description: '직원 이직률 20% 이하',
          icon: Icons.trending_down,
          color: AppColors.success,
          category: BadgeCategory.environment,
          priority: 5,
        );

      case BadgeType.highRenewalRate:
        return const TrustBadge(
          type: BadgeType.highRenewalRate,
          label: '재계약률 높음',
          description: '재계약률 70% 이상',
          icon: Icons.autorenew,
          color: AppColors.aquaMint,
          category: BadgeCategory.environment,
          priority: 6,
        );

      // === 구인자용: 신뢰성 ===
      case BadgeType.businessVerified:
        return const TrustBadge(
          type: BadgeType.businessVerified,
          label: '사업자 인증',
          description: '사업자 등록 인증 완료',
          icon: Icons.verified,
          color: AppColors.electricBlue,
          category: BadgeCategory.trustworthy,
          isHighlighted: true,
          priority: 7,
        );

      case BadgeType.excellentWorkplace:
        return const TrustBadge(
          type: BadgeType.excellentWorkplace,
          label: '우수 사업장',
          description: '종합 평점 4.7 이상',
          icon: Icons.emoji_events,
          color: Color(0xFFFFA000),  // amber
          category: BadgeCategory.trustworthy,
          isHighlighted: true,
          priority: 8,
        );
    }
  }

  /// 여러 뱃지를 한 번에 생성
  static List<TrustBadge> fromTypes(List<BadgeType> types) {
    return types.map((type) => TrustBadge.fromType(type)).toList();
  }

  /// 우선순위 순으로 정렬
  static List<TrustBadge> sortByPriority(List<TrustBadge> badges) {
    final sorted = List<TrustBadge>.from(badges);
    sorted.sort((a, b) => a.priority.compareTo(b.priority));
    return sorted;
  }

  /// 강조 뱃지만 필터링
  static List<TrustBadge> filterHighlighted(List<TrustBadge> badges) {
    return badges.where((badge) => badge.isHighlighted).toList();
  }

  @override
  String toString() {
    return 'TrustBadge(type: $type, label: $label, priority: $priority)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TrustBadge && other.type == type;
  }

  @override
  int get hashCode => type.hashCode;
}
