import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';

import 'core/themes/app_theme.dart';
import 'screens/settings/account_profile_screen.dart';
import 'screens/station_profile_screen.dart';
import 'screens/main_dashboard_screen.dart';
import 'screens/prices_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/search_screen.dart';

class NavigationLayoutScreen extends StatefulWidget {
  const NavigationLayoutScreen({super.key});

  @override
  State<NavigationLayoutScreen> createState() => _NavigationLayoutScreenState();
}

class _NavigationLayoutScreenState extends State<NavigationLayoutScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: AppColors.backgroundWhite,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          const MainDashboardScreen(),
          const PricesScreen(),
          const WaterStationProfileScreen(),
          SettingsScreen(
            onOpenAccountProfile: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AccountProfileScreen()),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: GNav(
                    selectedIndex: _currentIndex,
                    onTabChange: (index) =>
                        setState(() => _currentIndex = index),
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    rippleColor: AppColors.primaryBlue.withValues(alpha: 0.1),
                    hoverColor: AppColors.primaryBlue.withValues(alpha: 0.06),
                    haptic: true,
                    tabBorderRadius: 999,
                    tabBackgroundColor: AppColors.primaryBlue.withValues(
                      alpha: 0.12,
                    ),
                    gap: 8,
                    activeColor: AppColors.primaryBlue,
                    color: AppColors.textGrey,
                    iconSize: 24,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    textStyle: AppTextStyles.subtitle.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryBlue,
                    ),
                    tabs: const [
                      GButton(icon: Icons.list_alt_rounded, text: 'Orders'),
                      GButton(icon: Icons.local_offer_outlined, text: 'Prices'),
                      GButton(icon: Icons.storefront_outlined, text: 'Station'),
                      GButton(icon: Icons.settings_outlined, text: 'Settings'),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: IconButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SearchScreen()),
                  );
                },
                icon: const Icon(Icons.search_rounded),
                color: AppColors.primaryBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
