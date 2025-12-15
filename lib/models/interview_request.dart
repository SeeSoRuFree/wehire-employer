import 'candidate.dart';

/// 인터뷰 요청 상태
enum InterviewRequestStatus {
  /// 대기중 - 프로가 매칭 의뢰한 상태
  pending,

  /// 인터뷰 요청됨 - 매니저가 인터뷰 요청
  interviewRequested,

  /// 수락됨 - 프로가 인터뷰 수락
  accepted,

  /// 일정 조율중
  scheduling,

  /// 인터뷰 예정
  scheduled,

  /// 인터뷰 완료
  interviewCompleted,

  /// 합격
  passed,

  /// 불합격
  rejected,

  /// 취소됨 (드롭)
  dropped,
}

extension InterviewRequestStatusExtension on InterviewRequestStatus {
  String get displayName {
    switch (this) {
      case InterviewRequestStatus.pending:
        return '검토 대기';
      case InterviewRequestStatus.interviewRequested:
        return '인터뷰 요청';
      case InterviewRequestStatus.accepted:
        return '수락됨';
      case InterviewRequestStatus.scheduling:
        return '일정 조율중';
      case InterviewRequestStatus.scheduled:
        return '인터뷰 예정';
      case InterviewRequestStatus.interviewCompleted:
        return '인터뷰 완료';
      case InterviewRequestStatus.passed:
        return '합격';
      case InterviewRequestStatus.rejected:
        return '불합격';
      case InterviewRequestStatus.dropped:
        return '취소됨';
    }
  }

  bool get isActive {
    return this == InterviewRequestStatus.pending ||
        this == InterviewRequestStatus.interviewRequested ||
        this == InterviewRequestStatus.accepted ||
        this == InterviewRequestStatus.scheduling ||
        this == InterviewRequestStatus.scheduled;
  }

  bool get isCompleted {
    return this == InterviewRequestStatus.passed ||
        this == InterviewRequestStatus.rejected ||
        this == InterviewRequestStatus.dropped ||
        this == InterviewRequestStatus.interviewCompleted;
  }
}

/// 인터뷰 요청 모델
class InterviewRequest {
  final String id;
  final Candidate candidate;
  final InterviewRequestStatus status;
  final DateTime requestedAt;
  final DateTime? scheduledAt;
  final String? notes;
  final bool isFromRecommendation;
  final String? interviewLocation;

  const InterviewRequest({
    required this.id,
    required this.candidate,
    required this.status,
    required this.requestedAt,
    this.scheduledAt,
    this.notes,
    this.isFromRecommendation = false,
    this.interviewLocation,
  });
}

/// Mock 인터뷰 요청 데이터
final List<InterviewRequest> mockInterviewRequests = [
  InterviewRequest(
    id: 'req_1',
    candidate: mockCandidates[0], // 김민지
    status: InterviewRequestStatus.pending,
    requestedAt: DateTime.now().subtract(const Duration(hours: 2)),
    isFromRecommendation: false,
  ),
  InterviewRequest(
    id: 'req_2',
    candidate: mockCandidates[1], // 이수진
    status: InterviewRequestStatus.scheduled,
    requestedAt: DateTime.now().subtract(const Duration(days: 1)),
    scheduledAt: DateTime.now().add(const Duration(days: 2)),
    isFromRecommendation: true,
    interviewLocation: '본원 3층 면접실',
  ),
  InterviewRequest(
    id: 'req_3',
    candidate: mockCandidates[3], // 최영희
    status: InterviewRequestStatus.interviewCompleted,
    requestedAt: DateTime.now().subtract(const Duration(days: 3)),
    scheduledAt: DateTime.now().subtract(const Duration(days: 1)),
    notes: '인터뷰 완료, 결과 검토 중',
    isFromRecommendation: true,
    interviewLocation: '본원 3층 면접실',
  ),
  InterviewRequest(
    id: 'req_4',
    candidate: mockCandidates[6], // 윤지아
    status: InterviewRequestStatus.passed,
    requestedAt: DateTime.now().subtract(const Duration(days: 5)),
    scheduledAt: DateTime.now().subtract(const Duration(days: 3)),
    notes: '합격! 계약 진행 예정',
    isFromRecommendation: false,
    interviewLocation: '본원 3층 면접실',
  ),
];
