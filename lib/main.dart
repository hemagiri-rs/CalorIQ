import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config.dart';
import 'providers/meal_provider.dart';
import 'providers/user_provider.dart';
import 'screens/home_screen.dart';
import 'screens/log_meal_screen.dart';
import 'screens/meal_plan_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/progress_screen.dart';
import 'services/gemini_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NutriAiApp());
}

class NutriAiApp extends StatelessWidget {
  const NutriAiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Provider<GeminiService>(
      create: (_) => GeminiService(apiKey: geminiApiKey),
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => UserProvider()),
          ChangeNotifierProvider(create: (_) => MealProvider()),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'NutriAI',
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF2E7D32),
              brightness: Brightness.light,
            ),
            scaffoldBackgroundColor: const Color(0xFFF4FAF4),
            appBarTheme: const AppBarTheme(
              centerTitle: true,
              backgroundColor: Colors.transparent,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
            ),
            cardTheme: CardThemeData(
              color: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(color: Colors.green.shade100),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(color: Color(0xFF2E7D32), width: 1.2),
              ),
            ),
          ),
          home: const AppBootstrapper(),
        ),
      ),
    );
  }
}

class AppBootstrapper extends StatefulWidget {
  const AppBootstrapper({super.key});

  @override
  State<AppBootstrapper> createState() => _AppBootstrapperState();
}

class _AppBootstrapperState extends State<AppBootstrapper> {
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initialize();
    });
  }

  Future<void> _initialize() async {
    await Future.wait([
      context.read<UserProvider>().load(),
      context.read<MealProvider>().load(),
    ]);
    if (!mounted) {
      return;
    }
    setState(() {
      _ready = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const _SplashScreen();
    }

    return const AppGate();
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

final GlobalKey<MealPlanScreenState> _mealPlanKey = GlobalKey<MealPlanScreenState>();

class AppGate extends StatelessWidget {
  const AppGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<UserProvider, MealProvider>(
      builder: (context, userProvider, mealProvider, _) {
        if (userProvider.isLoading || mealProvider.isLoading) {
          return const _SplashScreen();
        }

        if (!userProvider.hasProfile) {
          return OnboardingScreen(
            onCompleted: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(builder: (_) => const AppGate()),
              );
            },
          );
        }

        return MainShell(mealPlanKey: _mealPlanKey);
      },
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.mealPlanKey});

  final GlobalKey<MealPlanScreenState> mealPlanKey;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  void _openMealPlanAndGenerate() {
    setState(() {
      _index = 1;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.mealPlanKey.currentState?.generateMealPlan();
    });
  }

  void _openLogTab() {
    setState(() {
      _index = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(onGenerateMealPlan: _openMealPlanAndGenerate),
      MealPlanScreen(key: widget.mealPlanKey),
      const LogMealScreen(),
      const ProgressScreen(),
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _index, children: pages),
      floatingActionButton: _index == 0
          ? FloatingActionButton.extended(
              onPressed: _openLogTab,
              icon: const Icon(Icons.add),
              label: const Text('Log a Meal'),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) {
          setState(() {
            _index = index;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.restaurant_menu_outlined), selectedIcon: Icon(Icons.restaurant_menu), label: 'Meal Plan'),
          NavigationDestination(icon: Icon(Icons.edit_note_outlined), selectedIcon: Icon(Icons.edit_note), label: 'Log'),
          NavigationDestination(icon: Icon(Icons.show_chart_outlined), selectedIcon: Icon(Icons.show_chart), label: 'Progress'),
        ],
      ),
    );
  }
}
