import 'package:shared_preferences/shared_preferences.dart';

/// 사업장 정보를 로컬에 저장하고 관리하는 싱글톤 서비스
///
/// SharedPreferences를 사용하여 회원가입 시 추출한 지역 정보를
/// 매칭 화면에서 자동으로 불러올 수 있도록 함
class BusinessInfoService {
  static const String _regionKey = 'business_region';
  static BusinessInfoService? _instance;
  SharedPreferences? _prefs;

  BusinessInfoService._();

  /// 싱글톤 인스턴스 접근
  static BusinessInfoService get instance {
    _instance ??= BusinessInfoService._();
    return _instance!;
  }

  /// SharedPreferences 초기화
  Future<void> _ensureInitialized() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// 사업장 지역 정보 저장
  ///
  /// 예시: await BusinessInfoService.instance.saveBusinessRegion('서울 강남');
  Future<void> saveBusinessRegion(String region) async {
    await _ensureInitialized();
    await _prefs!.setString(_regionKey, region);
  }

  /// 저장된 사업장 지역 정보 조회
  ///
  /// 반환값:
  /// - 저장된 지역이 있으면 해당 문자열 (예: '서울 강남')
  /// - 저장된 지역이 없으면 null
  Future<String?> getBusinessRegion() async {
    await _ensureInitialized();
    return _prefs!.getString(_regionKey);
  }

  /// 저장된 지역 정보 삭제 (테스트용)
  Future<void> clearBusinessRegion() async {
    await _ensureInitialized();
    await _prefs!.remove(_regionKey);
  }
}
