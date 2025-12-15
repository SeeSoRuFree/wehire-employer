/// 파트타임 근무 시간 범위 모델
class TimeRange {
  final double start;  // 시작 시간 (24시간 형식)
  final double end;    // 종료 시간 (24시간 형식)

  const TimeRange({
    required this.start,
    required this.end,
  });

  /// 최소 근무시간 검증 (2시간 이상)
  bool get isValid => (end - start) >= 2.0;

  /// 총 근무 시간 계산
  double get duration => end - start;

  /// 표시용 텍스트 (예: "9시 ~ 18시")
  String get displayText => '${start.toInt()}시 ~ ${end.toInt()}시';

  /// JSON 직렬화
  Map<String, dynamic> toJson() => {
        'start': start,
        'end': end,
      };

  /// JSON 역직렬화
  factory TimeRange.fromJson(Map<String, dynamic> json) => TimeRange(
        start: (json['start'] as num).toDouble(),
        end: (json['end'] as num).toDouble(),
      );

  @override
  String toString() => 'TimeRange(start: $start, end: $end)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TimeRange &&
          runtimeType == other.runtimeType &&
          start == other.start &&
          end == other.end;

  @override
  int get hashCode => start.hashCode ^ end.hashCode;
}
