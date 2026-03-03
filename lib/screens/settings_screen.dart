import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/themes/app_theme.dart';
import 'settings/billing_commission_screen.dart';
import 'settings/help_support_screen.dart';
import 'settings/privacy_screen.dart';
import 'settings/terms_agreements_screen.dart';
import '../widgets/app_widgets.dart';

class SettingsScreen extends StatelessWidget {
  final VoidCallback onOpenAccountProfile;

  const SettingsScreen({super.key, required this.onOpenAccountProfile});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const GradientPageHeader(
          title: 'Settings',
          subtitle: 'Manage app preferences',
          padding: EdgeInsets.fromLTRB(20, 20, 20, 20),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 120),
            children: [
              _settingTile(
                title: 'Account Profile',
                subtitle: 'Email ID and password settings',
                icon: Icons.person_outline_rounded,
                onTap: onOpenAccountProfile,
              ),
              const SizedBox(height: 12),
              _settingTile(
                title: 'Privacy',
                subtitle: 'Data and account security',
                icon: Icons.shield_outlined,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const PrivacyScreen()),
                  );
                },
              ),
              const SizedBox(height: 12),
              _settingTile(
                title: 'Terms & Agreements',
                subtitle: 'Read platform terms and conditions',
                icon: Icons.description_outlined,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const TermsAgreementsScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              _settingTile(
                title: 'Help & Support',
                subtitle: 'Contact support team',
                icon: Icons.help_outline_rounded,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const HelpSupportScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              _settingTile(
                title: 'Billing & Commission',
                subtitle: 'View 5% commission bills and trial status',
                icon: Icons.receipt_long_outlined,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const BillingCommissionScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              _settingTile(
                title: 'Log Out',
                subtitle: 'Sign out from this account',
                icon: Icons.logout_rounded,
                onTap: () async {
                  final shouldLogout = await showDialog<bool>(
                    context: context,
                    builder: (dialogContext) {
                      return AlertDialog(
                        title: const Text('Log out?'),
                        content: const Text(
                          'Are you sure you want to log out of your account?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.of(dialogContext).pop(false),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () =>
                                Navigator.of(dialogContext).pop(true),
                            child: const Text('Log Out'),
                          ),
                        ],
                      );
                    },
                  );

                  if (shouldLogout == true && context.mounted) {
                    await FirebaseAuth.instance.signOut();
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _settingTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
    String? bannerText,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: AppComponentStyles.elevatedCardDecoration(radius: 16),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: AppComponentStyles.iconContainerDecoration(
                  color: AppColors.primaryBlue,
                ),
                child: Icon(icon, color: AppColors.primaryBlue),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.title.copyWith(fontSize: 17),
                    ),
                    const SizedBox(height: 2),
                    Text(subtitle, style: AppTextStyles.subtitle),
                  ],
                ),
              ),
              if (bannerText != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    bannerText,
                    style: AppTextStyles.subtitle.copyWith(
                      fontSize: 11,
                      color: AppColors.primaryBlue,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.iconColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
