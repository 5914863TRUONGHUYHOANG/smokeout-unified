import 'package:material_ui/material_ui.dart';

import 'login.dart' show LoginScreen;
import 'home.dart' show HomeScreen;
import 'exercise.dart' show ExerciseScreen;
import 'my.dart' show MyScreen;
import 'ranking.dart' show RankingScreen;
import 'services/api_client.dart';
import 'services/health_sync_service.dart';
import 'services/notification_service.dart';

// 앱의 진입점은 main.dart 한 곳에서 관리합니다.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.init();
  await AppSession.instance.restoreSession();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smoke Out',
      theme: ThemeData(
        scaffoldBackgroundColor: HomeScreen.cream,
        colorSchemeSeed: HomeScreen.darkGreen,
        fontFamily: 'sans',
        useMaterial3: true,
      ),
      initialRoute: '/splash',
      routes: {
        '/': (context) => const LoginScreen(),
        '/splash': (context) => const SplashScreen(),
        '/home': (context) => const MainScreen(),
      },
    );
  }
}

// 홈 / 운동 / 랭킹 / MY를 같은 깊이의 탭으로 관리하는 공통 화면입니다.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;
  late final List<Widget> pages;

  @override
  void initState() {
    super.initState();
    pages = [
      HomeScreen(
        onGoToExercise: () => selectTab(1),
        onGoToRanking: () => selectTab(2),
      ),
      const ExerciseScreen(),
      const RankingScreen(),
      const MyScreen(),
    ];
    if (AppSession.instance.isLoggedIn &&
        AppSession.instance.summary != null) {
      NotificationService.instance.syncFromSettings(
        AppSession.instance.summary!.notifications,
        requestPermissionIfNeeded: true,
      );
    }
    if (AppSession.instance.isLoggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _recordAttendance();
      });
      HealthSyncService.instance.startRealtimeTracking();
    }
  }

  Future<void> _recordAttendance() async {
    try {
      final result = await AppSession.instance.recordAttendance();
      if (!mounted) return;
      if (result.checkedInToday) {
        final milestoneMessage = result.milestonePointsGranted > 0
            ? ', 연속 ${result.streakDays}일 달성 +${result.milestonePointsGranted}P'
            : '';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '출석 완료! +${result.attendancePointsGranted}P$milestoneMessage',
            ),
          ),
        );
      }
      final summary = await AppSession.instance.refreshSummary();
      NotificationService.instance.syncFromSettings(
        summary.notifications,
        requestPermissionIfNeeded: true,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('출석 정보를 불러오지 못했어요: $error')),
      );
    }
  }

  void selectTab(int index) {
    if (selectedIndex == index) return;
    setState(() => selectedIndex = index);
    if (AppSession.instance.isLoggedIn && index == 0) {
      _recordAttendance();
    } else if (AppSession.instance.isLoggedIn && index == 3) {
      AppSession.instance.refreshSummary().then((_) {}, onError: (_) {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HomeScreen.cream,
      body: IndexedStack(index: selectedIndex, children: pages),
      bottomNavigationBar: BottomAppBar(
        height: 70,
        padding: EdgeInsets.zero,
        color: const Color(0xFFF8F7F0),
        elevation: 0,
        child: Row(
          children: [
            _TabItem(
              icon: Icons.home,
              label: '홈',
              selected: selectedIndex == 0,
              onTap: () => selectTab(0),
            ),
            _TabItem(
              icon: Icons.directions_run,
              label: '운동',
              selected: selectedIndex == 1,
              onTap: () => selectTab(1),
            ),
            _TabItem(
              icon: Icons.emoji_events_outlined,
              label: '랭킹',
              selected: selectedIndex == 2,
              onTap: () => selectTab(2),
            ),
            _TabItem(
              icon: Icons.person_outline,
              label: 'MY',
              selected: selectedIndex == 3,
              onTap: () => selectTab(3),
            ),
          ],
        ),
      ),
    );
  }
}

// 기존의 호버/선택 색상을 공통으로 적용하는 하단 메뉴 버튼.
class _TabItem extends StatefulWidget {
  const _TabItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_TabItem> createState() => _TabItemState();
}

class _TabItemState extends State<_TabItem> {
  bool isHovered = false;

  static const Color darkGreen = Color(0xFF3F5C2B);
  static const Color hoverGreen = Color(0xFFE8F0D7);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: MouseRegion(
        onEnter: (_) => setState(() => isHovered = true),
        onExit: (_) => setState(() => isHovered = false),
        child: Material(
          color: isHovered ? hoverGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            hoverColor: Colors.transparent,
            splashColor: const Color(0xFFD6E5BF),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    widget.icon,
                    size: 24,
                    color: widget.selected ? darkGreen : Colors.grey,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.label,
                    style: TextStyle(
                      fontSize: 12,
                      color: widget.selected ? darkGreen : Colors.grey,
                      fontWeight: widget.selected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;

      final nextRoute =
          AppSession.instance.isLoggedIn ? '/home' : '/';

      Navigator.of(context).pushNamedAndRemoveUntil(
        nextRoute,
        (route) => false,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFEF7EA),
      body: SizedBox.expand(
        child: Image.asset(
          'assets/splash_logo.png',
          fit: BoxFit.cover,
          alignment: Alignment.center,
        ),
      ),
    );
  }
}