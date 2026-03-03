import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/themes/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'order_details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _activeOnly = false;
  bool _deliveredOnly = false;

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  Stream<QuerySnapshot<Map<String, dynamic>>> _ordersStream() {
    final uid = _uid;
    if (uid == null) {
      return const Stream.empty();
    }

    return FirebaseFirestore.instance
        .collection('orders')
        .where('stationId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matchesQuery(Map<String, dynamic> data) {
    final normalizedQuery = _searchQuery.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      return true;
    }

    final customerName = (data['customerName'] ?? '').toString().toLowerCase();
    final status = (data['status'] ?? '').toString().toLowerCase();
    final details = (data['details'] ?? data['itemSummary'] ?? '')
        .toString()
        .toLowerCase();
    final phone = (data['customerPhone'] ?? data['contactNumber'] ?? '')
        .toString()
        .toLowerCase();
    final address = _extractAddress(data).toLowerCase();

    return customerName.contains(normalizedQuery) ||
        status.contains(normalizedQuery) ||
        details.contains(normalizedQuery) ||
        phone.contains(normalizedQuery) ||
        address.contains(normalizedQuery);
  }

  bool _matchesFilters(Map<String, dynamic> data) {
    final status = _normalizeStatus((data['status'] ?? '').toString());
    final isDelivered = status == 'delivered' || status == 'done';
    final isCancelled = status == 'cancelled' || status == 'archived';
    final isActive = !isDelivered && !isCancelled;

    if (_activeOnly && !isActive) {
      return false;
    }

    if (_deliveredOnly && !isDelivered) {
      return false;
    }

    return true;
  }

  String _normalizeStatus(String status) {
    return status
        .trim()
        .toLowerCase()
        .replaceAll('_', ' ')
        .replaceAll('-', ' ')
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  String _extractAddress(Map<String, dynamic> data) {
    final rawAddress = data['deliveryAddress'] ?? data['address'];

    if (rawAddress is Map<String, dynamic>) {
      final parts = [
        rawAddress['street'],
        rawAddress['barangay'],
        rawAddress['municipality'],
        rawAddress['region'],
      ].where((e) => e != null && e.toString().trim().isNotEmpty).join(', ');

      return parts.isEmpty ? 'No address provided' : parts;
    }

    if (rawAddress is String && rawAddress.trim().isNotEmpty) {
      return rawAddress;
    }

    return 'No address provided';
  }

  Widget _buildSearchResultCard(Map<String, dynamic> data, String orderId) {
    final customerName = (data['customerName'] ?? 'Customer').toString();
    final details = (data['details'] ?? data['itemSummary'] ?? 'Order details')
        .toString();
    final address = _extractAddress(data);
    final status = (data['status'] ?? 'Pending').toString();

    return SearchResultCard(
      title: customerName,
      subtitle: details,
      supportingText: address,
      status: status,
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                OrderDetailsScreen(orderId: orderId, orderData: data),
          ),
        );
      },
    );
  }

  void _openFilterSheet() {
    bool tempActiveOnly = _activeOnly;
    bool tempDeliveredOnly = _deliveredOnly;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 18,
                    offset: const Offset(0, -6),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Filters',
                          style: AppTextStyles.title.copyWith(fontSize: 20),
                        ),
                        TextButton(
                          onPressed: () {
                            setModalState(() {
                              tempActiveOnly = false;
                              tempDeliveredOnly = false;
                            });
                          },
                          child: Text(
                            'Reset',
                            style: AppTextStyles.subtitle.copyWith(
                              color: AppColors.primaryBlue,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile.adaptive(
                      value: tempActiveOnly,
                      onChanged: (value) {
                        setModalState(() => tempActiveOnly = value);
                      },
                      activeThumbColor: AppColors.primaryBlue,
                      activeTrackColor: AppColors.primaryBlue.withValues(
                        alpha: 0.4,
                      ),
                      title: Text(
                        'Active orders only',
                        style: AppTextStyles.subtitle.copyWith(
                          color: AppColors.textDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      contentPadding: EdgeInsets.zero,
                    ),
                    SwitchListTile.adaptive(
                      value: tempDeliveredOnly,
                      onChanged: (value) {
                        setModalState(() => tempDeliveredOnly = value);
                      },
                      activeThumbColor: AppColors.primaryBlue,
                      activeTrackColor: AppColors.primaryBlue.withValues(
                        alpha: 0.4,
                      ),
                      title: Text(
                        'Delivered only',
                        style: AppTextStyles.subtitle.copyWith(
                          color: AppColors.textDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      contentPadding: EdgeInsets.zero,
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _activeOnly = tempActiveOnly;
                            _deliveredOnly = tempDeliveredOnly;
                          });
                          Navigator.of(context).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          'Apply Filters',
                          style: AppTextStyles.buttonText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              SearchPageTopBar(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value.trim().toLowerCase();
                  });
                },
                onFilterTap: _openFilterSheet,
                hintText: 'Search customer, address, item, status...',
              ),
              const SizedBox(height: 16),
              Expanded(
                child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: _ordersStream(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.only(top: 40),
                          child: CircularProgressIndicator(
                            color: AppColors.primaryBlue,
                          ),
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Text('Unable to load orders right now.'),
                        ),
                      );
                    }

                    final docs =
                        snapshot.data?.docs ??
                        <QueryDocumentSnapshot<Map<String, dynamic>>>[];

                    final filtered = docs.where((doc) {
                      final data = doc.data();
                      return _matchesQuery(data) && _matchesFilters(data);
                    }).toList();

                    return SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SearchResultsHeader(
                            title: _searchQuery.isEmpty
                                ? 'Recent Orders'
                                : 'Search Results',
                            resultCount: filtered.length,
                          ),
                          const SizedBox(height: 12),
                          if (filtered.isEmpty)
                            SearchEmptyStateCard(
                              message: _searchQuery.isEmpty
                                  ? 'No orders found for your station yet.'
                                  : 'No orders match your current search.',
                            )
                          else
                            for (
                              var index = 0;
                              index < filtered.length;
                              index++
                            ) ...[
                              _buildSearchResultCard(
                                filtered[index].data(),
                                filtered[index].id,
                              ),
                              if (index != filtered.length - 1)
                                const SizedBox(height: 12),
                            ],
                          SizedBox(
                            height: MediaQuery.of(context).padding.bottom + 20,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
