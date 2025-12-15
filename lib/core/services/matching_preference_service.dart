import 'package:shared_preferences/shared_preferences.dart';
import '../../models/matching_type.dart';

/// 매칭 방식 설정을 관리하는 서비스
class MatchingPreferenceService {
  static const String _matchingTypeKey = 'matching_type';
  static const String _matchingTypeSetKey = 'matching_type_set';

  static MatchingPreferenceService? _instance;
  SharedPreferences? _prefs;

  MatchingPreferenceService._();

  static MatchingPreferenceService get instance {
    _instance ??= MatchingPreferenceService._();
    return _instance!;
  }

  Future<void> _ensureInitialized() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// 매칭 타입이 설정되어 있는지 확인
  Future<bool> isMatchingTypeSet() async {
    await _ensureInitialized();
    return _prefs!.getBool(_matchingTypeSetKey) ?? false;
  }

  /// 현재 설정된 매칭 타입 가져오기
  Future<MatchingType> getMatchingType() async {
    await _ensureInitialized();
    final typeString = _prefs!.getString(_matchingTypeKey);
    if (typeString == 'interview') {
      return MatchingType.interview;
    }
    return MatchingType.instant; // 기본값
  }

  /// 매칭 타입 설정
  Future<void> setMatchingType(MatchingType type) async {
    await _ensureInitialized();
    await _prefs!.setString(_matchingTypeKey, type.name);
    await _prefs!.setBool(_matchingTypeSetKey, true);
  }

  /// 매칭 타입 설정 초기화 (테스트/디버그용)
  Future<void> clearMatchingType() async {
    await _ensureInitialized();
    await _prefs!.remove(_matchingTypeKey);
    await _prefs!.remove(_matchingTypeSetKey);
  }
}
