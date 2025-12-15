/// 사업장 주소를 파싱하여 매칭 화면의 지역 옵션으로 변환하는 유틸리티
class AddressParser {
  /// 주소 문자열에서 지역 정보를 추출
  ///
  /// 예시:
  /// - "서울특별시 강남구 테헤란로 123" → "서울 강남"
  /// - "서울 서초구 서초대로 456" → "서울 서초"
  /// - "경기도 성남시..." → null (매칭 옵션에 없음)
  static String? parseRegion(String address) {
    final regionMap = {
      '강남구': '서울 강남',
      '서초구': '서울 서초',
      '송파구': '서울 송파',
      '강동구': '서울 강동',
      '마포구': '서울 마포',
    };

    for (var entry in regionMap.entries) {
      if (address.contains(entry.key)) {
        return entry.value;
      }
    }

    return null;  // 매칭되는 지역이 없음
  }
}
