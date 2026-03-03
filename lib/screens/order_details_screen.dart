import 'package:flutter/material.dart';

import '../core/themes/app_theme.dart';

class OrderDetailsScreen extends StatelessWidget {
  final String orderId;
  final Map<String, dynamic> orderData;
  final String? primaryActionLabel;
  final Future<void> Function()? onPrimaryAction;

  const OrderDetailsScreen({
    super.key,
    required this.orderId,
    required this.orderData,
    this.primaryActionLabel,
    this.onPrimaryAction,
  });

  @override
  Widget build(BuildContext context) {
    // Extract data
    ((orderData['status'] as String?) ?? '').toUpperCase().trim();
    final contactNumber =
        ((orderData['customerPhone'] ?? orderData['contactNumber'])
            as String?) ??
        '-';

    // Address extraction
    String address = 'No address provided';
    final rawAddress = orderData['deliveryAddress'] ?? orderData['address'];
    if (rawAddress is Map<String, dynamic>) {
      final parts = [
        rawAddress['street'],
        rawAddress['barangay'],
        rawAddress['municipality'],
        rawAddress['region'],
      ].where((e) => e != null && e.toString().trim().isNotEmpty).join(', ');
      if (parts.isNotEmpty) address = parts;
    } else if (rawAddress is String && rawAddress.isNotEmpty) {
      address = rawAddress;
    }

    // Landmark extraction (if available in address map)
    String? landmark;
    if (rawAddress is Map<String, dynamic>) {
      landmark = rawAddress['landmark'] ?? rawAddress['label'];
    }

    // Item summary
    final items =
        (orderData['details'] ?? orderData['itemSummary'] ?? 'Order details')
            as String;

    // Financials
    final totalAmount = _toDouble(
      orderData['totalAmount'] ??
          orderData['amount'] ??
          orderData['total'] ??
          orderData['orderTotal'] ??
          orderData['grandTotal'] ??
          orderData['price'],
    );

    // Attempt to extract breakdown if available
    final unitPrice = _toDouble(orderData['unitPrice']);
    final containerPrice = _toDouble(orderData['containerPrice']);
    final deliveryFee = _toDouble(orderData['deliveryFee']);
    final subtotal = _toDouble(orderData['subtotal']);
    final paymentMethod =
        (orderData['paymentMethod'] as String?) ?? 'COD'; // Default to COD

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Order Summary'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order Summary Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _summaryRow('Order ID', '#$orderId', isBoldValue: true),
                  const Divider(
                    height: 32,
                    thickness: 1,
                    color: Color(0xFFF1F5F9),
                  ),
                  _summaryRow('Items', items, valueAlignRight: true),
                  const SizedBox(height: 12),
                  if (unitPrice != null) ...[
                    _summaryRow(
                      'Unit Price',
                      '₱${unitPrice.toStringAsFixed(2)}',
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (containerPrice != null) ...[
                    _summaryRow(
                      'Container Price',
                      '₱${containerPrice.toStringAsFixed(2)}',
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (deliveryFee != null) ...[
                    _summaryRow(
                      'Delivery Fee',
                      '₱${deliveryFee.toStringAsFixed(2)}',
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (subtotal != null) ...[
                    _summaryRow('Subtotal', '₱${subtotal.toStringAsFixed(2)}'),
                    const SizedBox(height: 8),
                  ],
                  _summaryRow('Payment Method', paymentMethod),
                  const Divider(
                    height: 32,
                    thickness: 1,
                    color: Color(0xFFF1F5F9),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Amount',
                        style: AppTextStyles.title.copyWith(fontSize: 16),
                      ),
                      Text(
                        '₱${(totalAmount ?? 0).toStringAsFixed(2)}',
                        style: AppTextStyles.title.copyWith(
                          fontSize: 20,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Delivery Address Header
            Text(
              'Delivery Address',
              style: AppTextStyles.title.copyWith(fontSize: 18),
            ),
            const SizedBox(height: 12),

            // Delivery Address Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.location_on,
                    color: AppColors.primaryBlue,
                    size: 24,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          landmark ?? 'Delivery Location',
                          style: AppTextStyles.title.copyWith(fontSize: 16),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          address,
                          style: AppTextStyles.subtitle.copyWith(
                            fontSize: 14,
                            color: AppColors.textGrey,
                            height: 1.4,
                          ),
                        ),
                        if (contactNumber != '-') ...[
                          const SizedBox(height: 8),
                          Text(
                            contactNumber,
                            style: AppTextStyles.subtitle.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Action Buttons
            if (onPrimaryAction != null && primaryActionLabel != null) ...[
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () async {
                    await onPrimaryAction!.call();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    primaryActionLabel!,
                    style: AppTextStyles.buttonText.copyWith(fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            SizedBox(
              width: double.infinity,
              height: 56,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: AppColors.primaryBlue.withValues(alpha: 0.5),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  'Back to Orders',
                  style: AppTextStyles.buttonText.copyWith(
                    color: AppColors.primaryBlue,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(
    String label,
    String value, {
    bool isBoldValue = false,
    bool valueAlignRight = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.subtitle.copyWith(
            fontSize: 14,
            color: AppColors.textGrey,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: AppTextStyles.subtitle.copyWith(
              fontSize: 14,
              fontWeight: isBoldValue ? FontWeight.w700 : FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
        ),
      ],
    );
  }

  double? _toDouble(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value.trim());
    }
    return null;
  }
}
