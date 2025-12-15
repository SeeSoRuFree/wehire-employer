import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/matching_preference_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/matching_type.dart';

/// 매칭 타입에 따라 적절한 화면으로 라우팅하는 스크린
class MatchingRouterScreen extends StatefulWidget {
  const MatchingRouterScreen({super.key});

  @override
  State<MatchingRouterScreen> createState() => _MatchingRouterScreenState();
}

class _MatchingRouterScreenState extends State<MatchingRouterScreen> {
  @override
  void initState() {
    super.initState();
    _checkAndRoute();
  }

  Future<void> _checkAndRoute() async {
    final service = MatchingPreferenceService.instance;

    // 매칭 타입이 설정되어 있는지 확인
    final isSet = await service.isMatchingTypeSet();

    if (!mounted) return;

    if (!isSet) {
      // 설정되지 않았으면 선택 화면으로
      context.go('/select-matching-type');
      return;
    }

    // 설정된 타입에 따라 라우팅
    final type = await service.getMatchingType();

    if (!mounted) return;

    switch (type) {
      case MatchingType.instant:
        context.go('/matching/instant');
        break;
      case MatchingType.interview:
        context.go('/matching/interview');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    // 로딩 화면
    return Scaffold(
      backgroundColor: AppColors.lightGrey,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.handshake,
                color: Colors.white,
                size: 40,
              ),
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(
              color: AppColors.deepPurple,
            ),
            const SizedBox(height: 16),
            Text(
              '매칭 준비중...',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.grey600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
