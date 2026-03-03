import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/themes/app_theme.dart';
import '../../widgets/app_widgets.dart';

class BillingCommissionScreen extends StatelessWidget {
  const BillingCommissionScreen({super.key});

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  int? _toInt(dynamic value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      return int.tryParse(value.trim());
    }
    return null;
  }

  double? _toDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value.trim());
    }
    return null;
  }

  DateTime? _toDate(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  String _formatCurrency(double amount) {
    return '₱${amount.toStringAsFixed(2)}';
  }

  String _formatDate(DateTime? date) {
    if (date == null) {
      return '—';
    }

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    final month = months[date.month - 1];
    return '$month ${date.day}, ${date.year}';
  }

  Widget _trialSection(String uid) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('station_applications')
          .doc(uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            decoration: AppComponentStyles.elevatedCardDecoration(radius: 16),
            child: const Center(
              child: CircularProgressIndicator(color: AppColors.primaryBlue),
            ),
          );
        }

        final data = snapshot.data?.data() ?? <String, dynamic>{};
        final trialMonths = _toInt(data['trialMonths']);
        final trialEndsAt = _toDate(
          data['trialEndsAt'] ?? data['freeTrialEndsAt'],
        );
        final commissionRate = _toDouble(data['commissionRate']) ?? 0.05;
        final trialActive =
            trialEndsAt != null && DateTime.now().isBefore(trialEndsAt);

        final trialStatusText = trialEndsAt == null
            ? 'Trial period is not configured yet.'
            : trialActive
            ? 'Free trial active until ${_formatDate(trialEndsAt)}'
            : 'Free trial ended on ${_formatDate(trialEndsAt)}';

        final monthsText = trialMonths == null ? '—' : '$trialMonths month(s)';

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: AppComponentStyles.elevatedCardDecoration(radius: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Plan Overview',
                style: AppTextStyles.title.copyWith(fontSize: 17),
              ),
              const SizedBox(height: 10),
              Text(
                trialStatusText,
                style: AppTextStyles.subtitle.copyWith(
                  color: AppColors.textDark,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Free Trial Length: $monthsText',
                style: AppTextStyles.subtitle.copyWith(fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                'Commission Rate: ${(commissionRate * 100).toStringAsFixed(0)}%',
                style: AppTextStyles.subtitle.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryBlue,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _invoiceSection(String uid) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('invoices')
          .where('stationId', isEqualTo: uid)
          .orderBy('createdAt', descending: true)
          .limit(20)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            decoration: AppComponentStyles.elevatedCardDecoration(radius: 16),
            child: const Center(
              child: CircularProgressIndicator(color: AppColors.primaryBlue),
            ),
          );
        }

        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return const DetailTextCard(
            title: 'No Bills Yet',
            body:
                'Your commission invoices will appear here once your free trial ends and billing is generated.',
          );
        }

        return Column(
          children: docs.map((doc) {
            final data = doc.data();
            final amountDue = _toDouble(data['amountDue']) ?? 0;
            final grossSales = _toDouble(data['grossSales']) ?? 0;
            final commissionRate = _toDouble(data['commissionRate']) ?? 0.05;
            final dueAt = _toDate(data['dueAt']);
            final status = ((data['status'] as String?) ?? 'unpaid')
                .trim()
                .toUpperCase();

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: AppComponentStyles.elevatedCardDecoration(
                  radius: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Amount Due: ${_formatCurrency(amountDue)}',
                            style: AppTextStyles.title.copyWith(
                              fontSize: 17,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlue.withValues(
                              alpha: 0.12,
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            status,
                            style: AppTextStyles.subtitle.copyWith(
                              fontSize: 11,
                              color: AppColors.primaryBlue,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Gross Sales: ${_formatCurrency(grossSales)}',
                      style: AppTextStyles.subtitle.copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Rate: ${(commissionRate * 100).toStringAsFixed(0)}% • Due: ${_formatDate(dueAt)}',
                      style: AppTextStyles.subtitle.copyWith(fontSize: 13),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = _uid;

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      body: Column(
        children: [
          const CompactDetailHeader(title: 'Billing & Commission'),
          PageListBody(
            children: [
              if (uid == null)
                const DetailTextCard(
                  title: 'Sign In Required',
                  body: 'Please sign in again to view your billing details.',
                )
              else ...[
                _trialSection(uid),
                const SizedBox(height: 12),
                Text(
                  'Bills',
                  style: AppTextStyles.title.copyWith(fontSize: 20),
                ),
                const SizedBox(height: 8),
                _invoiceSection(uid),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
