import 'package:material_ui/material_ui.dart';

import 'routes/app_tabs.dart';
import 'screens/community_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/events_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/trees_screen.dart';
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
  late ThemeMode _themeMode;
  late _AppStage _stage;
  late bool _onboardingComplete;
  int _selectedIndex = AppTabs.home;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.storage?.loadThemeMode() ?? ThemeMode.system;
    _onboardingComplete = widget.storage?.loadOnboardingComplete() ?? false;
    _stage = widget.skipIntro ? _AppStage.home : _AppStage.splash;
  }

  Future<void> _handleThemeModeChanged(ThemeMode mode) async {
    setState(() => _themeMode = mode);
    await widget.storage?.saveThemeMode(mode);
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
      DashboardScreen(
        onCalculate: () => setState(() => _selectedIndex = AppTabs.trees),
        storage: widget.storage,
      ),
      TreesScreen(storage: widget.storage),
      EventsScreen(storage: widget.storage),
      CommunityScreen(storage: widget.storage),
      ProfileScreen(
        storage: widget.storage,
        themeMode: _themeMode,
        onThemeModeChanged: _handleThemeModeChanged,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: destinations),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
            tooltip: 'Home Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.park_outlined),
            selectedIcon: Icon(Icons.park_rounded),
            label: 'Trees',
            tooltip: 'Tree Catalogue & Tracking',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event_rounded),
            label: 'Events',
            tooltip: 'Plantation Events',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups_rounded),
            label: 'Community',
            tooltip: 'Community Feed',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
            tooltip: 'Profile & Settings',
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
