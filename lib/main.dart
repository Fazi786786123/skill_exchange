import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/skills_screen.dart';
import 'state/app_state.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const SkillExchangeApp(),
    ),
  );
}

class SkillExchangeApp extends StatelessWidget {
  const SkillExchangeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Student Skill Exchange',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const MainNavShell(),
    );
  }
}

class MainNavShell extends StatefulWidget {
  const MainNavShell({super.key});

  @override
  State<MainNavShell> createState() => _MainNavShellState();
}

class _MainNavShellState extends State<MainNavShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    SkillsScreen(),
    PlaceholderRequestsScreen(),
    PlaceholderSessionsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final pendingCount =
        appState.requests.where((r) => r.status == 'Pending').length;

    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.school_outlined),
            selectedIcon: Icon(Icons.school),
            label: 'Skills',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pendingCount > 0,
              label: Text('$pendingCount'),
              child: const Icon(Icons.swap_horiz),
            ),
            label: 'Requests',
          ),
          const NavigationDestination(
            icon: Icon(Icons.event_available),
            label: 'Sessions',
          ),
        ],
      ),
    );
  }
}

class PlaceholderRequestsScreen extends StatelessWidget {
  const PlaceholderRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Learning Requests')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text(
            'Laptop 2 module: RequestsScreen goes here\n(Send, view, accept/reject requests).',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class PlaceholderSessionsScreen extends StatelessWidget {
  const PlaceholderSessionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sessions & Feedback')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text(
            'Laptop 2 module: SessionFeedbackScreen goes here\n(Schedule online/face-to-face sessions & ratings).',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}