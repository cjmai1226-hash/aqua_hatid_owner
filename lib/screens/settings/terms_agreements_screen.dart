import 'package:flutter/material.dart';

import '../../core/themes/app_theme.dart';
import '../../widgets/app_widgets.dart';

class TermsAgreementsScreen extends StatelessWidget {
  const TermsAgreementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      body: Column(
        children: [
          const CompactDetailHeader(title: 'Terms & Agreements'),
          const PageListBody(
            children: [
              DetailTextCard(
                title: 'Service Use',
                body:
                    'By using the owner app, you agree to manage your station profile and orders accurately and in good faith.',
              ),
              SizedBox(height: 12),
              DetailTextCard(
                title: 'Order Fulfillment',
                body:
                    'You are responsible for timely order confirmation, preparation, delivery updates, and customer communication.',
              ),
              SizedBox(height: 12),
              DetailTextCard(
                title: 'Pricing Responsibility',
                body:
                    'You are responsible for keeping product prices updated and honoring posted prices for accepted orders.',
              ),
              SizedBox(height: 12),
              DetailTextCard(
                title: 'Account Security',
                body:
                    'You are responsible for protecting your login credentials and immediately reporting suspicious access.',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
