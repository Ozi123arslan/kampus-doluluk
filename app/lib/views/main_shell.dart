import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import 'profile_screen.dart';
import 'venue_list_screen.dart';

/// Alt menü: Mekanlar | Profil. IndexedStack iki ekranı da canlı tutar,
/// sekme değişince liste kaldığı yerden devam eder.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: const [VenueListScreen(), ProfileScreen()]),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: AppColors.accentSoft,
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront, color: AppColors.accent),
            label: 'Mekanlar',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: AppColors.accent),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
