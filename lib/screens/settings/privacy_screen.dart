import 'package:flutter/material.dart';

import '../../core/themes/app_theme.dart';
import '../../widgets/app_widgets.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      body: Column(
        children: [
          const CompactDetailHeader(title: 'Privacy Policy'),
          const PageListBody(
            children: [
              DetailTextCard(
                title: 'Account Data',
                body:
                    'Your profile and station details are stored to operate your owner dashboard and order management.',
              ),
              SizedBox(height: 12),
              DetailTextCard(
                title: 'Order Data',
                body:
                    'Order details are used for fulfillment, tracking, and service quality improvements.',
              ),
              SizedBox(height: 12),
              DetailTextCard(
                title: 'Security',
                body:
                    'Password updates are processed through Firebase Authentication using re-authentication for account safety.',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
