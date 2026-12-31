import 'package:material_ui/material_ui.dart';

import 'screens/calculator_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/history_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/splash_screen.dart';
import 'services/local_storage_service.dart';
import 'theme/app_theme.dart';

enum _AppStage { splash, onboarding, home }

class RainWaterApp extends StatefulWidget {
  const RainWaterApp({
    super.key,
    this.storage,
    this.skipIntro = false,
    this.splashDuration = const Duration(milliseconds: 1800),
  });

  final LocalStorageService? storage;
  final bool skipIntro;
  final Duration splashDuration;

  @override
  State<RainWaterApp> createState() => _RainWaterAppState();
}

class _RainWaterAppState extends State<RainWaterApp> {
  final ThemeMode _themeMode = ThemeMode.system;
  late _AppStage _stage;
  late bool _onboardingComplete;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _onboardingComplete = widget.storage?.loadOnboardingComplete() ?? false;
    _stage = widget.skipIntro ? _AppStage.home : _AppStage.splash;
  }

  void _handleSplashFinished() {
    if (!mounted) {
      return;
    }
    setState(() {
      _stage = _onboardingComplete ? _AppStage.home : _AppStage.onboarding;
    });
  }

  Future<void> _handleOnboardingComplete() async {
    await widget.storage?.saveOnboardingComplete(true);
    if (!mounted) {
      return;
    }
    setState(() {
      _onboardingComplete = true;
      _stage = _AppStage.home;
    });
  }

  Widget _buildHomeShell() {
    final destinations = <Widget>[
      DashboardScreen(onCalculate: () => setState(() => _selectedIndex = 1)),
      const CalculatorScreen(),
      const HistoryScreen(),
      const GuideScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: destinations),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.calculate_outlined),
            selectedIcon: Icon(Icons.calculate),
            label: 'Calculate',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Guide',
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Widget activeScreen = switch (_stage) {
      _AppStage.splash => SplashScreen(
          onFinished: _handleSplashFinished,
          displayDuration: widget.splashDuration,
        ),
      _AppStage.onboarding => OnboardingScreen(
          onComplete: _handleOnboardingComplete,
        ),
      _AppStage.home => _buildHomeShell(),
    };

    return MaterialApp(
      title: 'TREVIA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: KeyedSubtree(
          key: ValueKey(_stage),
          child: activeScreen,
        ),
      ),
    );
  }
}
