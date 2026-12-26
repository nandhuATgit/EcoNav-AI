
import 'package:material_ui/material_ui.dart';
import 'screens/main_shell.dart';
import 'screens/rescue_login_screen.dart';
void main() {
  runApp(const EcoNavApp());
}

class EcoNavApp extends StatefulWidget {
  const EcoNavApp({super.key});

  @override
  State<EcoNavApp> createState() => _EcoNavAppState();
}

class _EcoNavAppState extends State<EcoNavApp> {
  ThemeMode _themeMode = ThemeMode.dark;
  bool _showSplash = true;
  final bool _testRescueLogin = false;

  void changeTheme(ThemeMode mode) {
    setState(() {
      _themeMode = mode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
  debugShowCheckedModeBanner: false,
  title: 'EcoNav AI',
  themeMode: _themeMode,

  // Keep your existing theme, darkTheme and home configuration.

      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B1220),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF19B6A0),
          brightness: Brightness.dark,
          surface: const Color(0xFF172438),
        ),
      ),

      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF3F6FA),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF087F72),
          brightness: Brightness.light,
        ),
      ),

     home: _showSplash
    ? SplashScreen(
        onFinished: () {
          setState(() {
            _showSplash = false;
          });
        },
      )
    : _testRescueLogin
        ? const RescueLoginScreen()
        : MainShell(
            themeMode: _themeMode,
            onThemeChanged: changeTheme,
          ),
    );
  }
}

// ANIMATED SPLASH SCREEN

class SplashScreen extends StatefulWidget {
  final VoidCallback onFinished;

  const SplashScreen({
    super.key,
    required this.onFinished,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _taglineAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.65, curve: Curves.easeIn),
    );

    _scaleAnimation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOutBack),
      ),
    );

    _taglineAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.45, 1.0, curve: Curves.easeIn),
    );

    _controller.forward();

    // Automatically open the home screen
    Future.delayed(const Duration(milliseconds: 2800), () {
      if (mounted) {
        widget.onFinished();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1220),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            // ANIMATED LOGO
            FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Container(
                  height: 110,
                  width: 110,
                  decoration: BoxDecoration(
                    color: const Color(0xFF15352F),
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(
                      color: const Color(0xFF19B6A0),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF19B6A0)
                            .withValues(alpha: 0.3),
                        blurRadius: 35,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.shield_rounded,
                    color: Color(0xFF19B6A0),
                    size: 65,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            // APP NAME
            FadeTransition(
              opacity: _fadeAnimation,
              child: const Text(
                'EcoNav AI',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // TAGLINE
            FadeTransition(
              opacity: _taglineAnimation,
              child: const Column(
                children: [
                  Text(
                    'YOUR OFFLINE EMERGENCY COMPANION',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF19B6A0),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2,
                    ),
                  ),

                  SizedBox(height: 10),

                  Text(
                    'Stay prepared. Stay connected. Stay safe.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 45),

            // LOADING INDICATOR
            FadeTransition(
              opacity: _taglineAnimation,
              child: const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xFF19B6A0),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
