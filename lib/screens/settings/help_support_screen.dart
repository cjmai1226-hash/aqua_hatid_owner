import 'package:flutter/material.dart';

import '../../core/themes/app_theme.dart';
import '../../widgets/app_widgets.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      body: Column(
        children: [
          const CompactDetailHeader(title: 'Help & Support'),
          const PageListBody(
            children: [
              DetailIconTextCard(
                title: 'Email Support',
                details: 'aquahatid@gmail.com',
                icon: Icons.email_outlined,
              ),
              SizedBox(height: 12),
              DetailIconTextCard(
                title: 'Phone Support',
                details: '09155294445',
                icon: Icons.phone_outlined,
              ),
              SizedBox(height: 12),
              DetailIconTextCard(
                title: 'Support Hours',
                details: 'Monday to Saturday, 8:00 AM - 6:00 PM',
                icon: Icons.schedule_outlined,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
