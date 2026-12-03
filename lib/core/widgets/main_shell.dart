import 'package:flutter/material.dart';

import '../../features/attendance/presentation/attendance_screen.dart';
import '../../features/halaqa/presentation/halaqa_selection_screen.dart';
import '../../features/smart_summary/presentation/smart_summary_screen.dart';
import '../../features/statistics/presentation/statistics_screen.dart';
import '../theme/app_colors.dart';
import '../utils/responsive_helper.dart';

/// الهيكل الرئيسي للتنقل بين الشاشات الأربع بعد إعداد الحلقة الأولى.
/// يعرض BottomNavigationBar على الجوال وNavigationRail على التابلت.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  static const _screens = [
    AttendanceScreen(),
    StatisticsScreen(),
    SmartSummaryScreen(),
    HalaqaSelectionScreen(),
  ];

  static const _destinations = [
    NavigationDestination(
      icon: Icon(Icons.fact_check_outlined),
      selectedIcon: Icon(Icons.fact_check),
      label: 'التحضير',
    ),
    NavigationDestination(
      icon: Icon(Icons.bar_chart_outlined),
      selectedIcon: Icon(Icons.bar_chart),
      label: 'الإحصائيات',
    ),
    NavigationDestination(
      icon: Icon(Icons.auto_awesome_outlined),
      selectedIcon: Icon(Icons.auto_awesome),
      label: 'الملخص',
    ),
    NavigationDestination(
      icon: Icon(Icons.groups_outlined),
      selectedIcon: Icon(Icons.groups),
      label: 'الحلقات',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveHelper.isTablet(context);

    if (isTablet) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _currentIndex,
              onDestinationSelected: (index) {
                setState(() => _currentIndex = index);
              },
              labelType: NavigationRailLabelType.all,
              backgroundColor: Colors.white,
              indicatorColor: AppColors.emeraldGreen.withValues(alpha: 0.14),
              selectedIconTheme:
                  const IconThemeData(color: AppColors.emeraldGreen),
              selectedLabelTextStyle: const TextStyle(
                color: AppColors.emeraldGreen,
                fontWeight: FontWeight.w700,
              ),
              destinations: _destinations
                  .map(
                    (d) => NavigationRailDestination(
                      icon: d.icon,
                      selectedIcon: d.selectedIcon,
                      label: Text(d.label),
                    ),
                  )
                  .toList(),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: _screens[_currentIndex]),
          ],
        ),
      );
    }

    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        backgroundColor: Colors.white,
        indicatorColor: AppColors.emeraldGreen.withValues(alpha: 0.14),
        destinations: _destinations,
      ),
    );
  }
}
