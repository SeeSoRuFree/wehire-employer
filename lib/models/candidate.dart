import 'deposit.dart';
import 'trust_badge.dart';
import 'review.dart';

/// 후보자(프로) 정보 모델
class Candidate {
  // 기본 정보
  final String id;
  final String name;
  final String nameInitial;
  final String position;
  final int experienceYears;
  final List<String> certifications;
  final List<WorkExperience> workHistory;
  final List<String> preferredRegions;
  final String preferredWorkType;
  final int expectedSalary;
  final bool wantsTenureBonus;
  final double matchScore;
  final double? rating;
  final int? reviewCount;
  final String? introduction;
  final List<Review> reviews;  // 리뷰 목록

  // === 신뢰도 확장 필드 ===

  // Deposit 정보
  final bool hasActiveDeposit;        // 디파짓 보유 여부
  final Deposit? depositInfo;         // 디파짓 상세 정보

  // Community Tags
  final List<String> communityTags;   // 성향 태그 (최대 3개)
  final List<String> workStyleTags;   // 근무 스타일 태그

  // Trust Metrics (신뢰도 지표 원시 데이터)
  final int noShowCount;              // 노쇼 횟수
  final int completedContracts;       // 완료한 계약 수
  final int totalContracts;           // 총 계약 수
  final int averageEarlyMinutes;      // 평균 조기 출근 시간 (분)
  final int recommendationCount;      // 추천 받은 횟수
  final double averageTenureMonths;   // 평균 근속 기간 (개월)
  final int averageResponseMinutes;   // 평균 응답 시간 (분)
  final bool isCareerVerified;        // 경력 인증 여부
  final String? specialty;            // 전문 분야 (null이면 전문 분야 없음)

  const Candidate({
    // 기본 정보
    required this.id,
    required this.name,
    required this.nameInitial,
    required this.position,
    this.experienceYears = 0,
    this.certifications = const [],
    this.workHistory = const [],
    this.preferredRegions = const [],
    this.preferredWorkType = '풀타임',
    this.expectedSalary = 0,
    this.wantsTenureBonus = false,
    this.matchScore = 0.0,
    this.rating,
    this.reviewCount,
    this.introduction,
    this.reviews = const [],

    // 신뢰도 확장 필드
    this.hasActiveDeposit = false,
    this.depositInfo,
    this.communityTags = const [],
    this.workStyleTags = const [],
    this.noShowCount = 0,
    this.completedContracts = 0,
    this.totalContracts = 0,
    this.averageEarlyMinutes = 0,
    this.recommendationCount = 0,
    this.averageTenureMonths = 0.0,
    this.averageResponseMinutes = 0,
    this.isCareerVerified = false,
    this.specialty,
  });

  // === Computed Properties ===

  /// 재매칭률 (%)
  double get rematchRate {
    if (totalContracts == 0) return 0.0;
    return (completedContracts / totalContracts) * 100;
  }

  /// 계약 완료율 (%)
  double get completionRate {
    if (totalContracts == 0) return 0.0;
    return (completedContracts / totalContracts) * 100;
  }

  /// 획득한 뱃지 목록 (자동 계산)
  List<TrustBadge> get earnedBadges {
    final List<BadgeType> earnedTypes = [];

    // === 성실성 지표 ===
    if (noShowCount == 0 && completedContracts >= 3) {
      earnedTypes.add(BadgeType.noShowZero);
    }

    if (completionRate == 100 && completedContracts >= 3) {
      earnedTypes.add(BadgeType.perfectAttendance);
    }

    if (rematchRate >= 80) {
      earnedTypes.add(BadgeType.highRematchRate);
    }

    if (averageEarlyMinutes >= 10) {
      earnedTypes.add(BadgeType.earlyBird);
    }

    // === 경력/전문성 지표 ===
    if (isCareerVerified && experienceYears >= 5) {
      earnedTypes.add(BadgeType.careerVerified);
    }

    if (certifications.length >= 3) {
      earnedTypes.add(BadgeType.multiCertified);
    }

    if (experienceYears >= 10) {
      earnedTypes.add(BadgeType.veteran);
    }

    if (specialty != null) {
      earnedTypes.add(BadgeType.specialist);
    }

    // === 평판 지표 ===
    if (rating != null && rating! >= 4.5 && (reviewCount ?? 0) >= 10) {
      earnedTypes.add(BadgeType.highRating);
    }

    if (recommendationCount >= 20) {
      earnedTypes.add(BadgeType.manyRecommendations);
    }

    if (averageTenureMonths >= 6.0) {
      earnedTypes.add(BadgeType.longTermWorker);
    }

    if (averageResponseMinutes > 0 && averageResponseMinutes <= 60) {
      earnedTypes.add(BadgeType.fastResponder);
    }

    // BadgeType → TrustBadge 변환 및 우선순위 정렬
    final badges = TrustBadge.fromTypes(earnedTypes);
    return TrustBadge.sortByPriority(badges);
  }

  /// 강조 뱃지만 (우선순위 높은 뱃지)
  List<TrustBadge> get highlightedBadges {
    return TrustBadge.filterHighlighted(earnedBadges);
  }

  /// 상위 N개 뱃지 (카드 뷰용)
  List<TrustBadge> topBadges(int count) {
    return earnedBadges.take(count).toList();
  }

  String get formattedSalary => '${(expectedSalary / 10000).toStringAsFixed(0)}만원';
}

/// 경력 정보
class WorkExperience {
  final String companyName;
  final String position;
  final String startDate;
  final String endDate;
  final String duration;

  const WorkExperience({
    required this.companyName,
    required this.position,
    required this.startDate,
    required this.endDate,
    required this.duration,
  });
}

/// Mock 리뷰 데이터 - 후보자(김민지)에 대한 리뷰
final List<Review> _mockReviewsCand1 = [
  Review(
    id: 'rev_c1_1',
    targetId: 'cand_1',
    targetName: '김민지',
    reviewerName: '이영희',
    type: ReviewType.employerToSeeker,
    ratings: const ReviewRating(
      attendance: 5.0,
      workCompletion: 4.5,
      teamwork: 5.0,
    ),
    comment: '정말 성실하고 책임감 있는 위생사입니다. 환자들과의 소통도 원활하고 업무 처리가 정확해요.',
    createdAt: DateTime(2024, 11, 15),
    workPeriod: '3개월',
  ),
  Review(
    id: 'rev_c1_2',
    targetId: 'cand_1',
    targetName: '김민지',
    reviewerName: '박철수',
    type: ReviewType.employerToSeeker,
    ratings: const ReviewRating(
      attendance: 4.5,
      workCompletion: 5.0,
      teamwork: 4.5,
    ),
    comment: '업무 숙련도가 높고 꼼꼼합니다. 동료들과도 잘 어울려요.',
    createdAt: DateTime(2024, 10, 20),
    workPeriod: '6개월',
  ),
  Review(
    id: 'rev_c1_3',
    targetId: 'cand_1',
    targetName: '김민지',
    reviewerName: '최민수',
    type: ReviewType.employerToSeeker,
    ratings: const ReviewRating(
      attendance: 3.0,
      workCompletion: 3.5,
      teamwork: 3.0,
    ),
    comment: '업무는 잘 하는데 가끔 지각하는 경우가 있었습니다.',
    createdAt: DateTime(2024, 9, 5),
    workPeriod: '2개월',
    isBlurred: true,  // 민감 리뷰
  ),
  Review(
    id: 'rev_c1_4',
    targetId: 'cand_1',
    targetName: '김민지',
    reviewerName: '정수아',
    type: ReviewType.employerToSeeker,
    ratings: const ReviewRating(
      attendance: 5.0,
      workCompletion: 5.0,
      teamwork: 5.0,
    ),
    comment: '완벽한 근무 태도입니다. 다시 함께 일하고 싶어요!',
    createdAt: DateTime(2024, 8, 10),
    workPeriod: '4개월',
  ),
  Review(
    id: 'rev_c1_5',
    targetId: 'cand_1',
    targetName: '김민지',
    reviewerName: '강현우',
    type: ReviewType.employerToSeeker,
    ratings: const ReviewRating(
      attendance: 4.5,
      workCompletion: 4.0,
      teamwork: 5.0,
    ),
    comment: '친절하고 환자 응대가 좋습니다. 팀워크도 훌륭해요.',
    createdAt: DateTime(2024, 7, 25),
    workPeriod: '5개월',
  ),
];

/// Mock 후보자 데이터
final List<Candidate> mockCandidates = [
  Candidate(
    id: 'cand_1',
    name: '김민지',
    nameInitial: '김',
    position: '치과위생사',
    experienceYears: 3,
    certifications: ['치과위생사 면허', '방사선 안전교육'],
    workHistory: [
      WorkExperience(
        companyName: '서울 스마일 치과',
        position: '치과위생사',
        startDate: '2021.03',
        endDate: '2024.02',
        duration: '3년',
      ),
    ],
    preferredRegions: ['서울 강남', '서울 서초'],
    preferredWorkType: '풀타임',
    expectedSalary: 2800000,
    wantsTenureBonus: true,
    matchScore: 95,
    rating: 4.8,
    reviewCount: 12,
    introduction: '꼼꼼하고 친절한 치과위생사입니다.',
    // 신뢰도 확장 필드
    hasActiveDeposit: true,
    communityTags: ['꼼꼼하고 정확한 업무', '긍정적인 에너지', '팀워크 중시'],
    workStyleTags: ['장기 근무 선호'],
    noShowCount: 0,
    completedContracts: 15,
    totalContracts: 15,
    averageEarlyMinutes: 12,
    recommendationCount: 18,
    averageTenureMonths: 8.5,
    averageResponseMinutes: 25,
    isCareerVerified: false,
    specialty: '치과위생사',
    reviews: _mockReviewsCand1,
  ),
  const Candidate(
    id: 'cand_2',
    name: '이수진',
    nameInitial: '이',
    position: '치과위생사',
    experienceYears: 5,
    certifications: ['치과위생사 면허', '방사선 안전교육', 'BLS 자격증'],
    workHistory: [
      WorkExperience(
        companyName: '강남 프리미엄 치과',
        position: '수석 위생사',
        startDate: '2019.01',
        endDate: '2024.10',
        duration: '5년 10개월',
      ),
    ],
    preferredRegions: ['서울 강남', '서울 송파'],
    preferredWorkType: '풀타임',
    expectedSalary: 3200000,
    wantsTenureBonus: true,
    matchScore: 92,
    rating: 4.9,
    reviewCount: 28,
    introduction: '경력 5년차 베테랑 위생사입니다.',
    // 신뢰도 확장 필드
    hasActiveDeposit: true,
    communityTags: ['책임감 강함', '소통 능력 우수', '배움에 적극적'],
    workStyleTags: ['장기 근무 선호'],
    noShowCount: 0,
    completedContracts: 22,
    totalContracts: 22,
    averageEarlyMinutes: 15,
    recommendationCount: 28,
    averageTenureMonths: 11.5,
    averageResponseMinutes: 18,
    isCareerVerified: true,
    specialty: '치과위생사',
  ),
  const Candidate(
    id: 'cand_3',
    name: '박지현',
    nameInitial: '박',
    position: '치과위생사',
    experienceYears: 1,
    certifications: ['치과위생사 면허'],
    workHistory: [
      WorkExperience(
        companyName: '동네 이웃 치과',
        position: '치과위생사',
        startDate: '2023.06',
        endDate: '2024.08',
        duration: '1년 2개월',
      ),
    ],
    preferredRegions: ['서울 마포', '서울 서대문'],
    preferredWorkType: '파트타임',
    expectedSalary: 1800000,
    wantsTenureBonus: false,
    matchScore: 85,
    rating: 4.5,
    reviewCount: 5,
    introduction: '파트타임 근무 희망합니다.',
    // 신뢰도 확장 필드
    hasActiveDeposit: false,
    communityTags: ['빠른 적응력', '배움에 적극적'],
    workStyleTags: ['파트타임 전문'],
    noShowCount: 1,
    completedContracts: 4,
    totalContracts: 5,
    averageEarlyMinutes: 5,
    recommendationCount: 3,
    averageTenureMonths: 2.5,
    averageResponseMinutes: 45,
    isCareerVerified: false,
  ),
  const Candidate(
    id: 'cand_4',
    name: '최영희',
    nameInitial: '최',
    position: '치과위생사',
    experienceYears: 7,
    certifications: ['치과위생사 면허', '방사선 안전교육', '임플란트 전문교육'],
    workHistory: [
      WorkExperience(
        companyName: '압구정 스타 치과',
        position: '팀장',
        startDate: '2017.03',
        endDate: '2024.11',
        duration: '7년 8개월',
      ),
    ],
    preferredRegions: ['서울 강남'],
    preferredWorkType: '풀타임',
    expectedSalary: 3800000,
    wantsTenureBonus: true,
    matchScore: 98,
    rating: 5.0,
    reviewCount: 45,
    introduction: '임플란트 전문, 팀 리더 경험 있음.',
    // 신뢰도 확장 필드
    hasActiveDeposit: true,
    communityTags: ['팀워크 중시', '문제 해결 능력', '책임감 강함'],
    workStyleTags: ['장기 근무 선호'],
    noShowCount: 0,
    completedContracts: 28,
    totalContracts: 28,
    averageEarlyMinutes: 18,
    recommendationCount: 35,
    averageTenureMonths: 15.0,
    averageResponseMinutes: 12,
    isCareerVerified: true,
    specialty: '임플란트',
  ),
  const Candidate(
    id: 'cand_5',
    name: '정다은',
    nameInitial: '정',
    position: '치과위생사',
    experienceYears: 2,
    certifications: ['치과위생사 면허'],
    workHistory: [
      WorkExperience(
        companyName: '목동 가족 치과',
        position: '치과위생사',
        startDate: '2022.09',
        endDate: '2024.09',
        duration: '2년',
      ),
    ],
    preferredRegions: ['서울 양천', '서울 영등포'],
    preferredWorkType: '당일',
    expectedSalary: 150000,
    wantsTenureBonus: false,
    matchScore: 78,
    rating: 4.3,
    reviewCount: 8,
    introduction: '당일 대체 근무 가능합니다.',
    // 신뢰도 확장 필드
    hasActiveDeposit: false,
    communityTags: ['빠른 적응력', '긍정적인 에너지'],
    workStyleTags: ['당일 근무 가능'],
    noShowCount: 2,
    completedContracts: 18,
    totalContracts: 22,
    averageEarlyMinutes: 8,
    recommendationCount: 6,
    averageTenureMonths: 0.5,
    averageResponseMinutes: 35,
    isCareerVerified: false,
  ),
  const Candidate(
    id: 'cand_6',
    name: '한서연',
    nameInitial: '한',
    position: '치과위생사',
    experienceYears: 4,
    certifications: ['치과위생사 면허', '방사선 안전교육'],
    workHistory: [],
    preferredRegions: ['서울 강동', '서울 송파'],
    preferredWorkType: '풀타임',
    expectedSalary: 3000000,
    wantsTenureBonus: true,
    matchScore: 88,
    rating: 4.6,
    reviewCount: 15,
    introduction: '성실하게 근무하겠습니다.',
    // 신뢰도 확장 필드
    hasActiveDeposit: true,
    communityTags: ['꼼꼼하고 정확한 업무', '책임감 강함'],
    workStyleTags: ['장기 근무 선호'],
    noShowCount: 0,
    completedContracts: 12,
    totalContracts: 14,
    averageEarlyMinutes: 7,
    recommendationCount: 10,
    averageTenureMonths: 7.0,
    averageResponseMinutes: 50,
    isCareerVerified: false,
  ),
  const Candidate(
    id: 'cand_7',
    name: '윤지아',
    nameInitial: '윤',
    position: '치과위생사',
    experienceYears: 6,
    certifications: ['치과위생사 면허', 'BLS 자격증'],
    workHistory: [],
    preferredRegions: ['서울 서초', '서울 강남'],
    preferredWorkType: '풀타임',
    expectedSalary: 3500000,
    wantsTenureBonus: true,
    matchScore: 94,
    rating: 4.7,
    reviewCount: 22,
    introduction: '6년 경력의 숙련된 위생사입니다.',
    // 신뢰도 확장 필드
    hasActiveDeposit: true,
    communityTags: ['소통 능력 우수', '팀워크 중시', '긍정적인 에너지'],
    workStyleTags: ['장기 근무 선호'],
    noShowCount: 0,
    completedContracts: 20,
    totalContracts: 20,
    averageEarlyMinutes: 11,
    recommendationCount: 22,
    averageTenureMonths: 9.5,
    averageResponseMinutes: 28,
    isCareerVerified: true,
  ),
  const Candidate(
    id: 'cand_8',
    name: '송예린',
    nameInitial: '송',
    position: '치과위생사',
    experienceYears: 0,
    certifications: ['치과위생사 면허'],
    workHistory: [],
    preferredRegions: ['서울 전체'],
    preferredWorkType: '풀타임',
    expectedSalary: 2400000,
    wantsTenureBonus: false,
    matchScore: 72,
    rating: null,
    reviewCount: 0,
    introduction: '신입이지만 열심히 배우겠습니다.',
    // 신뢰도 확장 필드
    hasActiveDeposit: false,
    communityTags: ['배움에 적극적'],
    workStyleTags: [],
    noShowCount: 0,
    completedContracts: 0,
    totalContracts: 0,
    averageEarlyMinutes: 0,
    recommendationCount: 0,
    averageTenureMonths: 0.0,
    averageResponseMinutes: 0,
    isCareerVerified: false,
  ),
  const Candidate(
    id: 'cand_9',
    name: '임하늘',
    nameInitial: '임',
    position: '치과위생사',
    experienceYears: 3,
    certifications: ['치과위생사 면허'],
    workHistory: [],
    preferredRegions: ['서울 종로', '서울 중구'],
    preferredWorkType: '파트타임',
    expectedSalary: 2000000,
    wantsTenureBonus: false,
    matchScore: 80,
    rating: 4.4,
    reviewCount: 10,
    introduction: '오전 근무 희망.',
    // 신뢰도 확장 필드
    hasActiveDeposit: false,
    communityTags: ['꼼꼼하고 정확한 업무', '소통 능력 우수'],
    workStyleTags: ['파트타임 전문'],
    noShowCount: 0,
    completedContracts: 8,
    totalContracts: 10,
    averageEarlyMinutes: 6,
    recommendationCount: 7,
    averageTenureMonths: 4.0,
    averageResponseMinutes: 55,
    isCareerVerified: false,
  ),
  const Candidate(
    id: 'cand_10',
    name: '오민서',
    nameInitial: '오',
    position: '치과위생사',
    experienceYears: 8,
    certifications: ['치과위생사 면허', '방사선 안전교육', '교정 전문교육'],
    workHistory: [],
    preferredRegions: ['서울 강남', '서울 서초', '서울 송파'],
    preferredWorkType: '풀타임',
    expectedSalary: 4000000,
    wantsTenureBonus: true,
    matchScore: 99,
    rating: 4.9,
    reviewCount: 58,
    introduction: '교정 전문, 최고의 실력을 약속드립니다.',
    // 신뢰도 확장 필드
    hasActiveDeposit: true,
    communityTags: ['문제 해결 능력', '팀워크 중시', '책임감 강함'],
    workStyleTags: ['장기 근무 선호'],
    noShowCount: 0,
    completedContracts: 32,
    totalContracts: 32,
    averageEarlyMinutes: 20,
    recommendationCount: 45,
    averageTenureMonths: 18.0,
    averageResponseMinutes: 15,
    isCareerVerified: true,
    specialty: '교정',
  ),
];
