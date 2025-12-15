import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/screens/splash_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/onboarding/screens/matching_type_selection_screen.dart';
import '../features/matching/screens/matching_router_screen.dart';
import '../features/matching/screens/matching_screen.dart';
import '../features/matching/screens/match_result_screen.dart';
import '../features/matching/screens/interview/ats_dashboard_screen.dart';
import '../features/matching/screens/interview/candidate_search_screen.dart';
import '../features/matching/screens/interview/candidate_list_screen.dart';
import '../features/matching/screens/interview/interview_requests_screen.dart';
import '../features/matching/screens/interview/recommended_list_screen.dart';
import '../features/matching/screens/payment_screen.dart';
import '../features/staff/screens/staff_list_screen.dart';
import '../features/profile/screens/my_info_screen.dart';

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      // Splash
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      // Auth Routes
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      // 매칭 타입 선택 (온보딩)
      GoRoute(
        path: '/select-matching-type',
        builder: (context, state) => const MatchingTypeSelectionScreen(),
      ),

      // Main Shell with Bottom Navigation
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          // 매칭 라우터 - 타입에 따라 분기
          GoRoute(
            path: '/matching',
            builder: (context, state) => const MatchingRouterScreen(),
          ),
          // 바로 매칭형 (기존 매칭 화면)
          GoRoute(
            path: '/matching/instant',
            builder: (context, state) => const MatchingScreen(),
          ),
          // 인터뷰형 - ATS 대시보드
          GoRoute(
            path: '/matching/interview',
            builder: (context, state) => const AtsDashboardScreen(),
          ),
          // 인터뷰형 - 인재 검색
          GoRoute(
            path: '/matching/interview/search',
            builder: (context, state) => const CandidateSearchScreen(),
          ),
          // 인터뷰형 - 후보자 리스트
          GoRoute(
            path: '/matching/interview/candidates',
            builder: (context, state) => const CandidateListScreen(),
          ),
          // 인터뷰형 - 의뢰 관리
          GoRoute(
            path: '/matching/interview/requests',
            builder: (context, state) => const InterviewRequestsScreen(),
          ),
          // 인터뷰형 - 추천 인재
          GoRoute(
            path: '/matching/interview/recommended',
            builder: (context, state) => const RecommendedListScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const MyInfoScreen(),
          ),
          GoRoute(
            path: '/staff',
            builder: (context, state) => const StaffListScreen(),
          ),
        ],
      ),

      // Full Screen Routes (outside of shell)
      GoRoute(
        path: '/match-result',
        builder: (context, state) => const MatchResultScreen(),
      ),
      GoRoute(
        path: '/payment',
        builder: (context, state) => const PaymentScreen(),
      ),
    ],
  );
}

class MainShell extends StatefulWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    switch (index) {
      case 0:
        context.go('/matching');
        break;
      case 1:
        context.go('/profile');
        break;
      case 2:
        context.go('/staff');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Update selected index based on current route
    final location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/matching')) {
      _selectedIndex = 0;
    } else if (location.startsWith('/profile')) {
      _selectedIndex = 1;
    } else if (location.startsWith('/staff')) {
      _selectedIndex = 2;
    }

    return Scaffold(
      body: widget.child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.handshake_outlined),
            activeIcon: Icon(Icons.handshake),
            label: '매칭',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: '프로필',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_outline),
            activeIcon: Icon(Icons.people),
            label: '인력 관리',
          ),
        ],
      ),
    );
  }
}
