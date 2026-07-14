import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'models/app_state.dart';
import 'screens/home_screen.dart';
import 'screens/invest_screen.dart';
import 'screens/insurance_screen.dart';
import 'screens/wallet_screen.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    StateProvider(
      notifier: AppState(),
      child: const AurelApp(),
    ),
  );
}

// Custom InheritedNotifier to expose AppState to child screens without needing the Provider package.
class StateProvider extends InheritedNotifier<AppState> {
  const StateProvider({
    super.key,
    required super.notifier,
    required super.child,
  });

  static AppState of(BuildContext context) {
    final provider = context.dependOnInheritedWidgetOfExactType<StateProvider>();
    assert(provider != null, "No StateProvider found in context");
    return provider!.notifier!;
  }
}

class AurelApp extends StatelessWidget {
  const AurelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aurel Finance',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD1AA68), // Primary Gold
          primary: const Color(0xFFD1AA68),
          secondary: const Color(0xFF7A4E1A), // Deep Bronze Shadow
          error: const Color(0xFF7A4E1A),
          background: const Color(0xFFF2F2F2), // Silver Highlight
        ),
        textTheme: GoogleFonts.interTextTheme(Theme.of(context).textTheme),
        scaffoldBackgroundColor: const Color(0xFFF2F2F2),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF2F2F2),
          foregroundColor: Color(0xFF7A4E1A),
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _currentIndex = 0;
  
  final List<Widget> _screens = [
    const HomeScreen(),
    const InvestScreen(),
    const InsuranceScreen(),
    const WalletScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _currentIndex,
          children: _screens,
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFFF2F2F2),
        selectedItemColor: const Color(0xFFD1AA68), // Aurel Gold
        unselectedItemColor: const Color(0xFF8A8F96), // Dark Silver Shadow
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal, fontSize: 11),
        elevation: 10,
        items: [
          BottomNavigationBarItem(
            icon: Padding(
              padding: const EdgeInsets.only(bottom: 2.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 24, height: 3, color: Colors.transparent),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: 22,
                    height: 22,
                    child: Stack(
                      children: [
                        Positioned(
                          left: 0,
                          top: 0,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              border: Border.all(color: const Color(0xFF8A8F96), width: 1.8),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: const Color(0xFF8A8F96), width: 1.8),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            activeIcon: Padding(
              padding: const EdgeInsets.only(bottom: 2.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 24, height: 3, color: const Color(0xFFD1AA68)),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: 22,
                    height: 22,
                    child: Stack(
                      children: [
                        Positioned(
                          left: 0,
                          top: 0,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: const Color(0x60D1AA68),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: const Color(0xFFD1AA68),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            label: 'Aurel',
          ),
          BottomNavigationBarItem(
            icon: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 24, height: 3, color: Colors.transparent),
                const SizedBox(height: 4),
                const Icon(Icons.trending_up_outlined),
              ],
            ),
            activeIcon: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 24, height: 3, color: const Color(0xFFD1AA68)),
                const SizedBox(height: 4),
                const Icon(Icons.trending_up),
              ],
            ),
            label: 'Investment',
          ),
          BottomNavigationBarItem(
            icon: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 24, height: 3, color: Colors.transparent),
                const SizedBox(height: 4),
                const Icon(Icons.shield_outlined),
              ],
            ),
            activeIcon: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 24, height: 3, color: const Color(0xFFD1AA68)),
                const SizedBox(height: 4),
                const Icon(Icons.shield),
              ],
            ),
            label: 'Insurance',
          ),
          BottomNavigationBarItem(
            icon: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 24, height: 3, color: Colors.transparent),
                const SizedBox(height: 4),
                const Icon(Icons.account_balance_wallet_outlined),
              ],
            ),
            activeIcon: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 24, height: 3, color: const Color(0xFFD1AA68)),
                const SizedBox(height: 4),
                const Icon(Icons.account_balance_wallet),
              ],
            ),
            label: 'Wallet',
          ),
        ],
      ),
    );
  }
}
