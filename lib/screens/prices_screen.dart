import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/themes/app_theme.dart';
import '../widgets/app_widgets.dart';

class PricesScreen extends StatefulWidget {
  const PricesScreen({super.key});

  @override
  State<PricesScreen> createState() => _PricesScreenState();
}

class _PricesScreenState extends State<PricesScreen> {
  bool _isLoading = true;
  bool _isUpdating = false;

  final List<_PriceItem> _items = [
    _PriceItem(key: 'purifiedWater', name: 'Purified Water', price: 30),
    _PriceItem(key: 'mineralWater', name: 'Mineral Water', price: 40),
    _PriceItem(key: 'alkalineWater', name: 'Alkaline Water', price: 50),
    _PriceItem(key: 'newContainer', name: 'New Container', price: 180),
    _PriceItem(key: 'deliveryFee', name: 'Delivery Fee', price: 20),
  ];

  @override
  void initState() {
    super.initState();
    _loadPrices();
  }

  Future<void> _loadPrices() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      return;
    }

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('station_applications')
          .doc(currentUser.uid)
          .get();

      final data = snapshot.data();
      final prices = (data?['prices'] as Map<String, dynamic>?) ?? {};

      if (!mounted) {
        return;
      }

      setState(() {
        for (var i = 0; i < _items.length; i++) {
          final raw = prices[_items[i].key];
          final parsed = _toDouble(raw);
          if (parsed != null) {
            _items[i] = _PriceItem(
              key: _items[i].key,
              name: _items[i].name,
              price: parsed,
            );
          }
        }
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _isLoading = false);
      _showMessage('Failed to load prices.');
    }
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

  Future<void> _updatePrice(int index, double parsed) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      _showMessage('Please sign in again.');
      return;
    }

    setState(() => _isUpdating = true);

    try {
      final item = _items[index];
      await FirebaseFirestore.instance
          .collection('station_applications')
          .doc(currentUser.uid)
          .set({
            'prices': {item.key: parsed},
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));

      if (!mounted) {
        return;
      }

      setState(() {
        _items[index] = _PriceItem(
          key: item.key,
          name: item.name,
          price: parsed,
        );
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      _showMessage('Failed to update price.');
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showUpdatePriceDialog(int index) async {
    final item = _items[index];
    final controller = TextEditingController(
      text: item.price.toStringAsFixed(0),
    );

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            'Update Price',
            style: AppTextStyles.title.copyWith(fontSize: 20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name,
                style: AppTextStyles.subtitle.copyWith(fontSize: 14),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: AppTextStyles.inputText,
                decoration: AppComponentStyles.inputDecoration(
                  hintText: 'Enter new price',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                'Cancel',
                style: AppTextStyles.subtitle.copyWith(
                  color: AppColors.textGrey,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: _isUpdating
                  ? null
                  : () async {
                      final parsed = double.tryParse(controller.text.trim());
                      if (parsed == null || parsed <= 0) {
                        _showMessage('Please enter a valid price.');
                        return;
                      }
                      await _updatePrice(index, parsed);
                      if (!dialogContext.mounted) {
                        return;
                      }
                      Navigator.of(dialogContext).pop();
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Update',
                style: AppTextStyles.buttonText.copyWith(fontSize: 14),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryBlue),
      );
    }

    return Column(
      children: [
        const GradientPageHeader(
          title: 'Price List',
          subtitle: 'Manage your water product prices',
          padding: EdgeInsets.fromLTRB(20, 20, 20, 20),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 120),
            children: [
              for (var i = 0; i < _items.length; i++) ...[
                _PriceCard(
                  title: _items[i].name,
                  value: '₱${_items[i].price.toStringAsFixed(0)}',
                  onEdit: () => _showUpdatePriceDialog(i),
                ),
                if (i != _items.length - 1) const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _PriceCard extends StatelessWidget {
  final String title;
  final String value;
  final VoidCallback onEdit;

  const _PriceCard({
    required this.title,
    required this.value,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: AppComponentStyles.elevatedCardDecoration(radius: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.title.copyWith(fontSize: 17),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: AppTextStyles.title.copyWith(
                  fontSize: 20,
                  color: AppColors.primaryBlue,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined),
                color: AppColors.primaryBlue,
                tooltip: 'Update price',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PriceItem {
  final String key;
  final String name;
  final double price;

  const _PriceItem({
    required this.key,
    required this.name,
    required this.price,
  });
}
