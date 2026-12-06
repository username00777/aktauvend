import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../services/app_state.dart';
import 'bonuses_screen.dart';
import 'home_screen.dart';
import 'map_screen.dart';
import 'play_screen.dart';
import 'profile_screen.dart';

/// Главный каркас приложения с нижней навигацией из 5 пунктов.
/// Использует IndexedStack для сохранения состояния всех вкладок
/// и перечитывает данные из SQLite при переключении вкладок.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  double _contentOpacity = 1.0;

  static const List<Widget> _tabs = [
    HomeScreen(),
    MapScreen(),
    PlayScreen(),
    BonusesScreen(),
    ProfileScreen(),
  ];

  void _onTabSelected(int index) {
    final state = context.read<AppState>();
    if (index == state.selectedTabIndex) return;

    setState(() => _contentOpacity = 0.0);
    Future.delayed(const Duration(milliseconds: 80), () {
      if (!mounted) return;
      state.setTabIndex(index);
      // При открытии Главной, Бонусов или Профиля обновляем данные из SQLite
      if (index == 0 || index == 3 || index == 4) {
        state.refreshUserData();
      }
      setState(() => _contentOpacity = 1.0);
    });
  }

  Widget _buildNavIcon(IconData icon, bool isSelected) {
    return SizedBox(
      width: 48,
      height: 32,
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primaryBlue.withOpacity(0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, size: 24),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = context.watch<AppState>().selectedTabIndex;

    return Scaffold(
      extendBody: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: AnimatedOpacity(
          opacity: _contentOpacity,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          child: IndexedStack(
            index: currentIndex,
            children: _tabs,
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: AppColors.darkText.withOpacity(0.12),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 68,
              child: BottomNavigationBar(
                currentIndex: currentIndex,
                onTap: _onTabSelected,
                elevation: 0,
                items: [
                  BottomNavigationBarItem(
                    icon: _buildNavIcon(Icons.home_outlined, currentIndex == 0),
                    activeIcon: _buildNavIcon(Icons.home_rounded, true),
                    label: AppConstants.tabHome,
                  ),
                  BottomNavigationBarItem(
                    icon: _buildNavIcon(
                      Icons.location_on_outlined,
                      currentIndex == 1,
                    ),
                    activeIcon: _buildNavIcon(Icons.location_on_rounded, true),
                    label: AppConstants.tabMap,
                  ),
                  BottomNavigationBarItem(
                    icon: _buildNavIcon(
                      Icons.sports_esports_outlined,
                      currentIndex == 2,
                    ),
                    activeIcon: _buildNavIcon(
                      Icons.sports_esports_rounded,
                      true,
                    ),
                    label: AppConstants.tabPlay,
                  ),
                  BottomNavigationBarItem(
                    icon: _buildNavIcon(
                      Icons.card_giftcard_outlined,
                      currentIndex == 3,
                    ),
                    activeIcon: _buildNavIcon(
                      Icons.card_giftcard_rounded,
                      true,
                    ),
                    label: AppConstants.tabBonuses,
                  ),
                  BottomNavigationBarItem(
                    icon: _buildNavIcon(
                      Icons.person_outline_rounded,
                      currentIndex == 4,
                    ),
                    activeIcon: _buildNavIcon(Icons.person_rounded, true),
                    label: AppConstants.tabProfile,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
