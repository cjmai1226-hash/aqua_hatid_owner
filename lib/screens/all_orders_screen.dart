import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/themes/app_theme.dart';
import 'order_details_screen.dart';
import '../widgets/app_widgets.dart';

class AllOrdersScreen extends StatefulWidget {
  const AllOrdersScreen({super.key});

  @override
  State<AllOrdersScreen> createState() => _AllOrdersScreenState();
}

class _AllOrdersScreenState extends State<AllOrdersScreen> {
  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  Stream<QuerySnapshot<Map<String, dynamic>>> _ordersStream() {
    final uid = _uid;
    if (uid == null) {
      return const Stream.empty();
    }

    // Similar stream but maybe without limits if any were present.
    // The original stream was already fetching everything active.
    return FirebaseFirestore.instance
        .collection('orders')
        .where('stationId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> _updateOrderStatus(String orderId, String status) async {
    try {
      await FirebaseFirestore.instance.collection('orders').doc(orderId).set({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update order status.')),
        );
      }
    }
  }

  void _openOrderDetails({
    required String orderId,
    required Map<String, dynamic> data,
    required String customerName,
    required String address,
    required String status,
    required String itemSummary,
    required String contactNumber,
    required List<String> tags,
  }) {
    String? actionLabel;
    Future<void> Function()? onAction;

    final s = status.toUpperCase();

    if (s == 'PENDING' || s == 'PLACED') {
      actionLabel = 'Accept Order';
      onAction = () async {
        await _updateOrderStatus(orderId, 'CONFIRMED');
        if (mounted) Navigator.pop(context);
      };
    } else if (s == 'CONFIRMED' || s == 'PREPARING') {
      actionLabel = 'Send Out for Delivery';
      onAction = () async {
        await _updateOrderStatus(orderId, 'ON WAY');
        if (mounted) Navigator.pop(context);
      };
    } else if (s == 'ON WAY' || s == 'DELIVERING' || s == 'OUT FOR DELIVERY') {
      actionLabel = 'Mark as Delivered';
      onAction = () async {
        await _updateOrderStatus(orderId, 'DELIVERED');
        if (mounted) Navigator.pop(context);
      };
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OrderDetailsScreen(
          orderId: orderId,
          orderData: {
            ...data,
            'customerName': customerName,
            'address': address,
            'status': status,
            'itemSummary': itemSummary,
            'contactNumber': contactNumber,
            'tags': tags,
          },
          primaryActionLabel: actionLabel,
          onPrimaryAction: onAction,
        ),
      ),
    );
  }

  Widget _buildTag(String text, {bool isPrimary = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isPrimary ? const Color(0xFFEFF6FF) : AppColors.inputBackground,
        borderRadius: BorderRadius.circular(8),
        border: isPrimary ? Border.all(color: const Color(0xFFBFDBFE)) : null,
      ),
      child: Text(
        text,
        style: AppTextStyles.subtitle.copyWith(
          fontSize: 12,
          color: isPrimary ? const Color(0xFF1D4ED8) : AppColors.textDark,
          fontWeight: isPrimary ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildOrderCard(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final customerName = (data['customerName'] as String?) ?? 'Customer';
    final status = ((data['status'] as String?) ?? '').toUpperCase().trim();

    final isPending =
        status == 'PENDING' || status == 'PLACED' || status == 'PROCESSING';

    final statusColor = isPending
        ? const Color(0xFFF97316)
        : AppColors.primaryBlue;
    final statusBgColor = isPending
        ? const Color(0xFFFFF3E0)
        : const Color(0xFFE6F7F6);

    String? buttonText;
    VoidCallback? onButtonPressed;
    bool isOutlined = false;

    if (isPending) {
      buttonText = 'Accept Order';
      onButtonPressed = () => _updateOrderStatus(doc.id, 'Confirmed');
    } else if (status == 'CONFIRMED' || status == 'PREPARING') {
      buttonText = 'Send Out for Delivery';
      onButtonPressed = () => _updateOrderStatus(doc.id, 'On Way');
    } else if (status == 'ON WAY' ||
        status == 'OUT FOR DELIVERY' ||
        status == 'DELIVERING') {
      buttonText = 'Mark as Delivered';
      onButtonPressed = () => _updateOrderStatus(doc.id, 'Delivered');
      isOutlined = true;
    }

    final contactNumber =
        ((data['customerPhone'] ?? data['contactNumber']) as String?) ?? '-';

    String address = 'No address provided';
    final rawAddress = data['deliveryAddress'] ?? data['address'];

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

    final itemSummary =
        (data['details'] ?? data['itemSummary'] ?? 'Order details') as String;

    final rawTags = (data['tags'] as List<dynamic>? ?? []);
    final List<String> tags;

    if (rawTags.isNotEmpty) {
      tags = rawTags.map((value) => value.toString()).toList();
    } else {
      tags = itemSummary.contains('•')
          ? itemSummary.split('•').map((e) => e.trim()).toList()
          : [itemSummary];
    }

    final visibleTags = tags;

    return GestureDetector(
      onTap: () => _openOrderDetails(
        orderId: doc.id,
        data: data,
        customerName: customerName,
        address: address,
        status: status,
        itemSummary: itemSummary,
        contactNumber: contactNumber,
        tags: visibleTags,
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: AppComponentStyles.elevatedCardDecoration(
          radius: 20,
          shadowOpacity: 0.04,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.title.copyWith(fontSize: 18),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            size: 14,
                            color: AppColors.iconColor,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              address,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.subtitle.copyWith(
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusBgColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    status,
                    style: AppTextStyles.subtitle.copyWith(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (visibleTags.isNotEmpty)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < visibleTags.length; i++)
                    _buildTag(
                      visibleTags[i],
                      isPrimary: i == visibleTags.length - 1,
                    ),
                ],
              )
            else
              Text(
                itemSummary,
                style: AppTextStyles.subtitle.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            const SizedBox(height: 20),
            if (buttonText != null)
              Row(
                children: [
                  Expanded(
                    child: isOutlined
                        ? SizedBox(
                            height: 56,
                            child: OutlinedButton(
                              onPressed: onButtonPressed,
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                  color: AppColors.primaryBlue,
                                  width: 1.5,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              child: Text(
                                buttonText,
                                style: AppTextStyles.buttonText.copyWith(
                                  color: AppColors.primaryBlue,
                                ),
                              ),
                            ),
                          )
                        : PrimaryButton(
                            text: buttonText,
                            onPressed: onButtonPressed!,
                          ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.inputBackground,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.info_outline,
                        color: AppColors.textGrey,
                      ),
                      onPressed: () => _openOrderDetails(
                        orderId: doc.id,
                        data: data,
                        customerName: customerName,
                        address: address,
                        status: status,
                        itemSummary: itemSummary,
                        contactNumber: contactNumber,
                        tags: visibleTags,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Orders'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
      ),
      backgroundColor: const Color(0xFFF8FAFC),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _ordersStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];
          final activeDocs = docs.where((doc) {
            final status = ((doc.data()['status'] as String?) ?? '')
                .toUpperCase()
                .trim();
            // Show all relevant orders here. Maybe excluding archived if needed.
            return status != 'ARCHIVED';
          }).toList();

          // Sort: Pending -> Active -> Done
          activeDocs.sort((a, b) {
            final sA = ((a.data()['status'] as String?) ?? '').toUpperCase();
            final sB = ((b.data()['status'] as String?) ?? '').toUpperCase();

            int getPriority(String s) {
              if (s == 'PENDING' || s == 'PLACED') return 0;
              if (s == 'CONFIRMED' ||
                  s == 'PREPARING' ||
                  s == 'ON WAY' ||
                  s == 'OUT FOR DELIVERY') {
                return 1;
              }
              if (s == 'DELIVERED' || s == 'DONE') return 2;
              return 3;
            }

            final pA = getPriority(sA);
            final pB = getPriority(sB);

            if (pA != pB) return pA.compareTo(pB);

            // Secondary sort: Newest first
            final tA =
                (a.data()['createdAt'] as Timestamp?)?.toDate() ?? DateTime(0);
            final tB =
                (b.data()['createdAt'] as Timestamp?)?.toDate() ?? DateTime(0);
            return tB.compareTo(tA);
          });

          if (activeDocs.isEmpty) {
            return const Center(child: Text('No orders found.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: activeDocs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              return _buildOrderCard(activeDocs[index]);
            },
          );
        },
      ),
    );
  }
}
