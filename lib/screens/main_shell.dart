
import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';
import 'ai_screen.dart';
import 'home_screen.dart';
import 'maps_screen.dart';
import 'messages_screen.dart';
import 'resources_screen.dart';

class MainShell extends StatefulWidget {
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;

  const MainShell({
    super.key,
    required this.themeMode,
    required this.onThemeChanged,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  void _openMessages() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const MessagesScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);

    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          setState(() => _index = 0);
        }
      },
      child: Scaffold(
        backgroundColor: p.background,

        body: IndexedStack(
          index: _index,
          children: [
            HomeScreen(
              themeMode: widget.themeMode,
              onThemeChanged: widget.onThemeChanged,
              onNavigate: (i) {
                setState(() => _index = i);
              },
              onOpenMessages: _openMessages,
            ),
            const AiScreen(),
            const MapsScreen(),
            const ResourcesScreen(),
          ],
        ),

        bottomNavigationBar: NavigationBar(
          backgroundColor: p.cardColor,
          indicatorColor: Palette.teal.withValues(alpha: 0.18),
          selectedIndex: _index,
          onDestinationSelected: (i) {
            setState(() => _index = i);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.smart_toy_outlined),
              selectedIcon: Icon(Icons.smart_toy_rounded),
              label: 'AI',
            ),
            NavigationDestination(
              icon: Icon(Icons.map_outlined),
              selectedIcon: Icon(Icons.map_rounded),
              label: 'Maps',
            ),
            NavigationDestination(
              icon: Icon(Icons.local_hospital_outlined),
              selectedIcon: Icon(Icons.local_hospital_rounded),
              label: 'Resources',
            ),
          ],
        ),
      ),
    );
  }
}
