import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/core/responsive/responsive_center.dart';
import 'package:scan_project/features/home/presentation/home_screen.dart';
import 'package:scan_project/features/library/presentation/view/folders_screen.dart';
import 'package:scan_project/features/library/presentation/view/history_screen.dart';
import 'package:scan_project/features/profile/presentation/view/profile_screen.dart';

/// الهيكل الرئيسي بعد تسجيل الدخول.
/// موبايل: بار تنقل تحت. شاشة عريضة: شريط جانبي. والمحتوى واحد.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    // بيخلي الشاشة تتحدث لما اللغة تتغير
    // ignore: unnecessary_statements
    context.locale;

    final items = <_NavItem>[
      const _NavItem(Icons.home_outlined, Icons.home, LocaleKeys.home),
      const _NavItem(Icons.history, Icons.history, LocaleKeys.navHistory),
      const _NavItem(
        Icons.folder_outlined,
        Icons.folder,
        LocaleKeys.navFolders,
      ),
      const _NavItem(
        Icons.person_outline,
        Icons.person,
        LocaleKeys.navProfile,
      ),
    ];

    // IndexedStack بيحافظ على حالة كل تاب لما تبدّلي بينهم
    final body = IndexedStack(
      index: _index,
      children: const [
        HomeScreen(),
        HistoryScreen(),
        FoldersScreen(),
        ProfileScreen(),
      ],
    );

    final isWide = MediaQuery.sizeOf(context).width >= Breakpoints.tablet;

    if (isWide) {
      return Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              NavigationRail(
                selectedIndex: _index,
                onDestinationSelected: (i) => setState(() => _index = i),
                labelType: NavigationRailLabelType.all,
                destinations: [
                  for (final item in items)
                    NavigationRailDestination(
                      icon: Icon(item.icon),
                      selectedIcon: Icon(item.selectedIcon),
                      label: Text(item.labelKey.tr()),
                    ),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: body),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          for (final item in items)
            NavigationDestination(
              icon: Icon(item.icon),
              selectedIcon: Icon(item.selectedIcon),
              label: item.labelKey.tr(),
            ),
        ],
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.icon, this.selectedIcon, this.labelKey);

  final IconData icon;
  final IconData selectedIcon;
  final String labelKey;
}