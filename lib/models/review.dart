/// 리뷰 타입 - 누가 누구를 평가하는지
enum ReviewType {
  employerToSeeker,  // 구인자 → 구직자
  seekerToEmployer,  // 구직자 → 구인자
}

/// 개별 항목별 별점
class ReviewRating {
  // 구인자 → 구직자 평가 항목
  final double attendance;      // 근태
  final double workCompletion;  // 업무완결성
  final double teamwork;        // 동료관계

  // 구직자 → 구인자 평가 항목
  final double management;      // 병원장
  final double colleagues;      // 동료
  final double environment;     // 근무환경

  const ReviewRating({
    this.attendance = 0.0,
    this.workCompletion = 0.0,
    this.teamwork = 0.0,
    this.management = 0.0,
    this.colleagues = 0.0,
    this.environment = 0.0,
  });

  /// 구인자 → 구직자 평가 평균 (3개 항목)
  double get seekerAverage => (attendance + workCompletion + teamwork) / 3;

  /// 구직자 → 구인자 평가 평균 (3개 항목)
  double get employerAverage => (management + colleagues + environment) / 3;
}

/// 리뷰 모델
class Review {
  final String id;
  final String targetId;           // 평가 대상 ID (Candidate.id 또는 Hospital.id)
  final String targetName;         // 평가 대상 이름
  final String reviewerName;       // 작성자 이름 (초성으로 표시)
  final ReviewType type;           // 리뷰 타입
  final ReviewRating ratings;      // 항목별 별점
  final String comment;            // 텍스트 코멘트
  final DateTime createdAt;        // 작성일
  final bool isBlurred;            // 민감 리뷰 블러 처리 여부
  final String? workPeriod;        // 근무 기간 (예: "3개월")

  const Review({
    required this.id,
    required this.targetId,
    required this.targetName,
    required this.reviewerName,
    required this.type,
    required this.ratings,
    required this.comment,
    required this.createdAt,
    this.isBlurred = false,
    this.workPeriod,
  });

  /// 전체 평균 별점 (리뷰 타입에 따라 자동 계산)
  double get averageRating {
    return type == ReviewType.employerToSeeker
        ? ratings.seekerAverage
        : ratings.employerAverage;
  }

  /// 날짜 포맷팅 (예: "2024.12.01")
  String get formattedDate {
    return '${createdAt.year}.${createdAt.month.toString().padLeft(2, '0')}.${createdAt.day.toString().padLeft(2, '0')}';
  }

  /// 초성 변환 (예: "김민지" → "ㄱㅁㅈ")
  String get reviewerInitials {
    return _toKoreanInitials(reviewerName);
  }
}

/// 한글을 초성으로 변환하는 헬퍼 함수
String _toKoreanInitials(String text) {
  const List<String> initials = [
    'ㄱ', 'ㄲ', 'ㄴ', 'ㄷ', 'ㄸ', 'ㄹ', 'ㅁ', 'ㅂ', 'ㅃ',
    'ㅅ', 'ㅆ', 'ㅇ', 'ㅈ', 'ㅉ', 'ㅊ', 'ㅋ', 'ㅌ', 'ㅍ', 'ㅎ'
  ];

  final buffer = StringBuffer();

  for (int i = 0; i < text.length; i++) {
    final code = text.codeUnitAt(i);

    // 한글 유니코드 범위: 0xAC00 ~ 0xD7A3
    if (code >= 0xAC00 && code <= 0xD7A3) {
      final index = (code - 0xAC00) ~/ 588;  // 초성 인덱스 계산
      buffer.write(initials[index]);
    } else {
      // 한글이 아니면 그대로 표시 (숫자, 영문 등)
      buffer.write(text[i]);
    }
  }

  return buffer.toString();
}
