/// 매칭 방식 타입
enum MatchingType {
  /// 바로 매칭형 - 빠른 인력 매칭
  instant,

  /// 인터뷰형 - 면접 기반 채용
  interview,
}

extension MatchingTypeExtension on MatchingType {
  String get displayName {
    switch (this) {
      case MatchingType.instant:
        return '바로 매칭';
      case MatchingType.interview:
        return '인터뷰 매칭';
    }
  }

  String get description {
    switch (this) {
      case MatchingType.instant:
        return '조건에 맞는 프로를 빠르게 매칭';
      case MatchingType.interview:
        return '후보자를 검색하고 면접 후 채용';
    }
  }

  String get iconName {
    switch (this) {
      case MatchingType.instant:
        return 'flash_on';
      case MatchingType.interview:
        return 'assignment';
    }
  }
}
