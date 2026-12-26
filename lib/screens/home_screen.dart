
import 'package:material_ui/material_ui.dart';
import 'sos_screen.dart';
import 'rescue_login_screen.dart';
import 'admin_approval_screen.dart';

class HomeScreen extends StatelessWidget {
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;
  final ValueChanged<int> onNavigate;
  final VoidCallback onOpenMessages;

  const HomeScreen({
    super.key,
    required this.themeMode,
    required this.onThemeChanged,
    required this.onNavigate,
    required this.onOpenMessages,
  });

  static const Color teal = Color(0xFF19B6A0);
  static const Color blue = Color(0xFF4C91FF);
  static const Color red = Color(0xFFE64C59);

  bool get isDark => themeMode == ThemeMode.dark;

  Color get background =>
      isDark ? const Color(0xFF080D19) : const Color(0xFFF3F6FB);

  Color get cardColor =>
      isDark ? const Color(0xFF121B2C) : Colors.white;

  Color get heading =>
      isDark ? const Color(0xFFF1F5F9) : const Color(0xFF17243A);

  Color get muted =>
      isDark ? const Color(0xFF94A3B8) : const Color(0xFF68778D);

  Color get border =>
      isDark ? const Color(0xFF26344B) : const Color(0xFFE2E8F0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth > 650;

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: wide ? 32 : 20,
                vertical: 20,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 950),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _header(context),

                      const SizedBox(height: 30),

                      _welcomeSection(),

                      const SizedBox(height: 22),

                      _statusPanel(),

                      const SizedBox(height: 20),

                      if (wide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _sosCard(context)),
                            const SizedBox(width: 16),
                            Expanded(child: _systemStatusCard()),
                          ],
                        )
                      else ...[
                        _sosCard(context),
                        const SizedBox(height: 16),
                        _systemStatusCard(),
                      ],

                      const SizedBox(height: 30),

                      _sectionHeading(
                        'Emergency Assistance',
                        'Your essential disaster support tools',
                      ),

                      const SizedBox(height: 16),

                      _featureGrid(context, wide),

                      const SizedBox(height: 24),

                      _rescueTeamCard(context),

                      const SizedBox(height: 14),

                      _adminApprovalCard(context),

                      const SizedBox(height: 28),

                      _sectionHeading(
                        'Preparedness',
                        'Stay ready before an emergency happens',
                      ),

                      const SizedBox(height: 16),

                      if (wide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _checklistCard()),
                            const SizedBox(width: 16),
                            Expanded(child: _safetyCard()),
                          ],
                        )
                      else ...[
                        _checklistCard(),
                        const SizedBox(height: 15),
                        _safetyCard(),
                      ],

                      const SizedBox(height: 28),

                      Center(
                        child: Text(
                          'ECONAV AI  •  YOUR SAFETY COMPANION',
                          style: TextStyle(
                            color: muted,
                            fontSize: 10,
                            letterSpacing: 1.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // HEADER
  Widget _header(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 47,
          height: 47,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [teal, Color(0xFF2478B8)],
            ),
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: teal.withValues(alpha: 0.25),
                blurRadius: 15,
              ),
            ],
          ),
          child: const Icon(
            Icons.shield_rounded,
            color: Colors.white,
            size: 27,
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'EcoNav AI',
                style: TextStyle(
                  color: heading,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Disaster Assistance System',
                style: TextStyle(
                  color: muted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),

        IconButton(
          tooltip: 'Switch theme',
          onPressed: () {
            onThemeChanged(
              isDark ? ThemeMode.light : ThemeMode.dark,
            );
          },
          icon: Icon(
            isDark
                ? Icons.light_mode_rounded
                : Icons.dark_mode_rounded,
            color: heading,
          ),
        ),

        Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: border),
          ),
          child: IconButton(
            tooltip: 'Settings',
            onPressed: () => _showSettings(context),
            icon: Icon(
              Icons.settings_rounded,
              color: heading,
            ),
          ),
        ),
      ],
    );
  }

  // WELCOME SECTION
  Widget _welcomeSection() {
    final hour = DateTime.now().hour;

    final greeting = hour < 12
        ? 'Good Morning,'
        : hour < 17
            ? 'Good Afternoon,'
            : 'Good Evening,';

    final now = DateTime.now();

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];

    final date = '${now.day} ${months[now.month - 1]}, ${now.year}';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                style: TextStyle(
                  color: muted,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Stay Prepared.',
                style: TextStyle(
                  color: heading,
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                'Your safety is our priority.',
                style: TextStyle(
                  color: muted,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 8),

        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: border),
          ),
          child: Column(
            children: [
              Text(
                date,
                style: TextStyle(
                  color: heading,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Today',
                style: TextStyle(
                  color: muted,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // STATUS PANEL
  Widget _statusPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          _statusIcon(
            Icons.wifi_off_rounded,
            teal,
            const Color(0xFF153A38),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Offline-ready design',
                  style: TextStyle(
                    color: heading,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Access saved emergency information offline.',
                  style: TextStyle(
                    color: muted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),

          Icon(
            Icons.check_circle_rounded,
            color: teal,
            size: 21,
          ),
        ],
      ),
    );
  }

  // SOS PANEL
  Widget _sosCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF8E293A),
            Color(0xFF4C1F32),
          ],
        ),
        borderRadius: BorderRadius.circular(21),
        border: Border.all(
          color: const Color(0xFFEF6570).withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.emergency_rounded,
            color: Colors.white,
            size: 32,
          ),

          const SizedBox(height: 12),

          const Text(
            'Emergency SOS',
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Send request for help by one tap.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 17),

          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SosScreen(),
                ),
              ),
              icon: const Icon(Icons.sos_rounded),
              label: const Text(
                'SEND SOS ALERT',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFFB83243),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // SYSTEM STATUS
  Widget _systemStatusCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'System Overview',
            style: TextStyle(
              color: heading,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),

          const SizedBox(height: 16),

          _systemRow(
            Icons.location_on_rounded,
            'GPS navigation',
            'Integration pending',
            blue,
          ),

          const SizedBox(height: 14),

          _systemRow(
            Icons.storage_rounded,
            'Local resources',
            'Database integration pending',
            teal,
          ),

          const SizedBox(height: 14),

          _systemRow(
            Icons.smart_toy_rounded,
            'AI assistant',
            'Model integration pending',
            const Color(0xFFB69CFF),
          ),
        ],
      ),
    );
  }

  Widget _systemRow(
    IconData icon,
    String title,
    String subtitle,
    Color color,
  ) {
    return Row(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: heading,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: TextStyle(
                  color: muted,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // SECTION TITLE
  Widget _sectionHeading(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: heading,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: TextStyle(
            color: muted,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  // FEATURE GRID
  Widget _featureGrid(BuildContext context, bool wide) {
    final features = [
      {
        'title': 'AI Assistant',
        'subtitle': 'Emergency guidance',
        'icon': Icons.smart_toy_rounded,
        'color': const Color(0xFF60A5FA),
        'bg': const Color(0xFF1C3554),
      },
      {
        'title': 'Navigation',
        'subtitle': 'Offline maps',
        'icon': Icons.map_rounded,
        'color': teal,
        'bg': const Color(0xFF153B38),
      },
      {
        'title': 'Resources',
        'subtitle': 'Hospitals and shelters',
        'icon': Icons.local_hospital_rounded,
        'color': const Color(0xFFF5A65B),
        'bg': const Color(0xFF493322),
      },
      {
        'title': 'Messages',
        'subtitle': 'Connect with others',
        'icon': Icons.forum_rounded,
        'color': const Color(0xFFB69CFF),
        'bg': const Color(0xFF342A50),
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: features.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: wide ? 4 : 2,
        crossAxisSpacing: 13,
        mainAxisSpacing: 13,
        childAspectRatio: wide ? 1.05 : 1.2,
      ),
      itemBuilder: (context, index) {
        final feature = features[index];

        final color = feature['color'] as Color;
        final icon = feature['icon'] as IconData;

        return InkWell(
          borderRadius: BorderRadius.circular(19),
          onTap: () {
            if (feature['title'] == 'Messages') {
              onOpenMessages();
            } else {
              onNavigate(index + 1);
            }
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(19),
              border: Border.all(color: border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: feature['bg'] as Color,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 24,
                  ),
                ),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      feature['title'] as String,
                      style: TextStyle(
                        color: heading,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      feature['subtitle'] as String,
                      style: TextStyle(
                        color: muted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // RESCUE TEAM ACCESS
  Widget _rescueTeamCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: teal.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: teal.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.shield_rounded,
              color: teal,
              size: 27,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Rescue Team Access',
                  style: TextStyle(
                    color: heading,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Login for authorised rescue team members.',
                  style: TextStyle(
                    color: muted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          IconButton(
            tooltip: 'Rescue Team Login',
            icon: const Icon(
              Icons.arrow_forward_ios_rounded,
              color: teal,
              size: 19,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const RescueLoginScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ADMIN APPROVAL
  Widget _adminApprovalCard(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(19),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const AdminApprovalScreen(),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(
            color: const Color(0xFFF5A65B).withValues(alpha: 0.5),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFF5A65B).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.admin_panel_settings_rounded,
                color: Color(0xFFF5A65B),
                size: 27,
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Admin Approval',
                    style: TextStyle(
                      color: heading,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Verify rescue members and resource entries.',
                    style: TextStyle(
                      color: muted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),

            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: Color(0xFFF5A65B),
              size: 19,
            ),
          ],
        ),
      ),
    );
  }

  // CHECKLIST
  Widget _checklistCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Emergency Checklist',
            style: TextStyle(
              color: heading,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 14),

          _checkItem('Keep your phone charged'),
          _checkItem('Save emergency contacts'),
          _checkItem('Prepare a first-aid kit'),
          _checkItem('Know your nearest shelter'),
        ],
      ),
    );
  }

  Widget _checkItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(
            Icons.check_circle_outline_rounded,
            color: teal,
            size: 19,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: muted,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // SAFETY CARD
  Widget _safetyCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _statusIcon(
            Icons.lightbulb_outline_rounded,
            const Color(0xFFF5B84B),
            const Color(0xFF44351E),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Safety reminder',
                  style: TextStyle(
                    color: heading,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  'Keep essential supplies ready and '
                  'learn the safest evacuation route in your area.',
                  style: TextStyle(
                    color: muted,
                    fontSize: 11,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusIcon(
    IconData icon,
    Color iconColor,
    Color backgroundColor,
  ) {
    return Container(
      width: 43,
      height: 43,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(
        icon,
        color: iconColor,
        size: 23,
      ),
    );
  }

  // SETTINGS BOTTOM SHEET
  void _showSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: cardColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(22, 15, 22, 30),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: muted,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  Row(
                    children: [
                      Icon(
                        Icons.settings_rounded,
                        color: teal,
                        size: 25,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Settings',
                        style: TextStyle(
                          color: heading,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  Text(
                    'Appearance',
                    style: TextStyle(
                      color: muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 12),

                  _themeOption(
                    context,
                    setSheetState,
                    ThemeMode.light,
                    Icons.light_mode_rounded,
                    'Light mode',
                    'Bright and clear appearance',
                  ),

                  const SizedBox(height: 9),

                  _themeOption(
                    context,
                    setSheetState,
                    ThemeMode.dark,
                    Icons.dark_mode_rounded,
                    'Dark mode',
                    'Comfortable dark appearance',
                  ),

                  const SizedBox(height: 9),

                  _themeOption(
                    context,
                    setSheetState,
                    ThemeMode.system,
                    Icons.settings_suggest_rounded,
                    'System default',
                    'Follow your device theme',
                  ),

                  const SizedBox(height: 22),

                  Divider(color: border),

                  const SizedBox(height: 12),

                  Text(
                    'EcoNav AI',
                    style: TextStyle(
                      color: heading,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    'Disaster Assistance System',
                    style: TextStyle(
                      color: muted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _themeOption(
    BuildContext context,
    StateSetter setSheetState,
    ThemeMode mode,
    IconData icon,
    String title,
    String subtitle,
  ) {
    final selected = themeMode == mode;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        onThemeChanged(mode);
        setSheetState(() {});
      },
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: selected
              ? teal.withValues(alpha: 0.12)
              : background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? teal : border,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: selected ? teal : muted,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: heading,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: muted,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              const Icon(
                Icons.check_circle_rounded,
                color: teal,
              ),
          ],
        ),
      ),
    );
  }
}
