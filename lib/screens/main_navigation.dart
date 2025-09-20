import 'package:flutter/material.dart';
import 'package:lunaflow/screens/cycle_track_gpt_screen.dart';
import 'package:lunaflow/utils/constants.dart';
import 'package:lunaflow/screens/home_screen.dart';
import 'package:lunaflow/screens/cycle_screen.dart';
import 'package:lunaflow/screens/fitness_screen.dart';
import 'package:lunaflow/screens/wellness_screen.dart';
import 'package:lunaflow/screens/profile_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();

  final List<Widget> _screens = const [
    HomeScreen(),
    // CycleScreen(),
CycleTrackerScreen(),
    FitnessScreen(),
    WellnessScreen(),
    ProfileScreen(),
  ];

  final List<NavItem> _navItems = const [
    NavItem(
      icon: AppIcons.home,
      selectedIcon: AppIcons.homeSelected,
      label: 'Home',
    ),
    NavItem(
      icon: AppIcons.cycle,
      selectedIcon: AppIcons.cycleSelected,
      label: 'Cycle',
    ),
    NavItem(
      icon: AppIcons.fitness,
      selectedIcon: AppIcons.fitnessSelected,
      label: 'Fitness',
    ),
    NavItem(
      icon: AppIcons.wellness,
      selectedIcon: AppIcons.wellnessSelected,
      label: 'Wellness',
    ),
    NavItem(
      icon: AppIcons.profile,
      selectedIcon: AppIcons.profileSelected,
      label: 'Profile',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.spacingM,
              vertical: AppConstants.spacingS,
            ),
            child: Row(
              children: _navItems.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;
                final isSelected = _currentIndex == index;

                return Expanded(
                  child: GestureDetector(
                    onTap: () => _onItemTapped(index),
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedContainer(
                      duration: AppConstants.shortAnimation,
                      padding: const EdgeInsets.symmetric(
                        vertical: AppConstants.spacingS,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedContainer(
                            duration: AppConstants.shortAnimation,
                            padding: const EdgeInsets.all(AppConstants.spacingS),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? _getNavItemColor(index).withValues(alpha: 0.2)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(AppConstants.radiusS),
                            ),
                            child: Icon(
                              isSelected ? item.selectedIcon : item.icon,
                              size: AppConstants.iconM,
                              color: isSelected
                                  ? _getNavItemColor(index)
                                  : Colors.grey[500],
                            ),
                          ),
                          const SizedBox(height: AppConstants.spacingXS),
                          AnimatedDefaultTextStyle(
                            duration: AppConstants.shortAnimation,
                            style: AppTextStyles.caption.copyWith(
                              color: isSelected
                                  ? _getNavItemColor(index)
                                  : Colors.grey[500],
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                            child: Text(item.label),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  void _onItemTapped(int index) {
    if (_currentIndex != index) {
      setState(() {
        _currentIndex = index;
      });
      _pageController.animateToPage(
        index,
        duration: AppConstants.navigationTransitionDuration,
        curve: Curves.easeInOut,
      );
    }
  }

  Color _getNavItemColor(int index) {
    switch (index) {
      case 0: // Home
        return PastelColors.teal;
      case 1: // Cycle
        return PastelColors.pink;
      case 2: // Fitness
        return PastelColors.lavender;
      case 3: // Wellness
        return PastelColors.mint;
      case 4: // Profile
        return PastelColors.peach;
      default:
        return PastelColors.teal;
    }
  }
}

class NavItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  const NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
}