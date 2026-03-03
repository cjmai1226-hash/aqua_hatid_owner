import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/themes/app_theme.dart';
import 'order_details_screen.dart';
import 'all_orders_screen.dart';
import '../widgets/app_widgets.dart';

class MainDashboardScreen extends StatefulWidget {
  const MainDashboardScreen({super.key});

  @override
  State<MainDashboardScreen> createState() => _MainDashboardScreenState();
}

class _MainDashboardScreenState extends State<MainDashboardScreen> {
  String _stationName = 'Station';
  bool _isOpen = true;
  bool _isUpdatingStationStatus = false;
  double? _profileRating;
  DashboardDateRange _selectedRange = DashboardDateRange.today;

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  @override
  void initState() {
    super.initState();
    _loadStationProfile();
  }

  Future<void> _loadStationProfile() async {
    final uid = _uid;
    if (uid == null) {
      return;
    }

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('station_applications')
          .doc(uid)
          .get();

      final data = snapshot.data();
      if (data == null || !mounted) {
        return;
      }

      setState(() {
        _stationName = (data['stationName'] as String?) ?? _stationName;
        _isOpen = (data['isOnline'] as bool?) ?? _isOpen;
        _profileRating = _toDouble(
          data['rating'] ?? data['averageRating'] ?? data['ratingAverage'],
        );
      });
    } catch (_) {
      if (mounted) {
        _showMessage('Failed to load dashboard data.');
      }
    }
  }

  Future<void> _updateStationStatus(bool isOpenValue) async {
    final uid = _uid;
    if (uid == null || _isUpdatingStationStatus) {
      return;
    }

    setState(() => _isUpdatingStationStatus = true);

    try {
      await FirebaseFirestore.instance
          .collection('station_applications')
          .doc(uid)
          .set({
            'isOnline': isOpenValue,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));

      if (!mounted) {
        return;
      }

      setState(() => _isOpen = isOpenValue);
    } catch (_) {
      if (mounted) {
        _showMessage('Failed to update station status.');
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdatingStationStatus = false);
      }
    }
  }

  Future<void> _updateOrderStatus(String orderId, String status) async {
    try {
      await FirebaseFirestore.instance.collection('orders').doc(orderId).set({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {
      if (mounted) {
        _showMessage('Failed to update order status.');
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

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

  double _extractOrderAmount(Map<String, dynamic> data) {
    final direct = _toDouble(
      data['totalAmount'] ??
          data['amount'] ??
          data['total'] ??
          data['orderTotal'] ??
          data['grandTotal'] ??
          data['price'],
    );
    if (direct != null) {
      return direct;
    }

    final payment = data['payment'];
    if (payment is Map<String, dynamic>) {
      final nested = _toDouble(
        payment['totalAmount'] ?? payment['amount'] ?? payment['total'],
      );
      if (nested != null) {
        return nested;
      }
    }

    return 0;
  }

  double? _extractOrderRating(Map<String, dynamic> data) {
    final direct = _toDouble(
      data['rating'] ?? data['customerRating'] ?? data['ownerRating'],
    );
    if (direct != null) {
      return direct;
    }

    final review = data['review'];
    if (review is Map<String, dynamic>) {
      return _toDouble(review['rating']);
    }

    return null;
  }

  DateTime? _extractOrderDate(Map<String, dynamic> data) {
    final raw =
        data['createdAt'] ??
        data['orderDate'] ??
        data['orderedAt'] ??
        data['date'];

    if (raw is Timestamp) {
      return raw.toDate();
    }

    if (raw is DateTime) {
      return raw;
    }

    if (raw is String) {
      return DateTime.tryParse(raw);
    }

    return null;
  }

  bool _isWithinSelectedRange(DateTime? date) {
    if (date == null) {
      return false;
    }

    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    final orderDay = DateTime(date.year, date.month, date.day);

    switch (_selectedRange) {
      case DashboardDateRange.today:
        return orderDay == startOfToday;
      case DashboardDateRange.last7Days:
        final rangeStart = startOfToday.subtract(const Duration(days: 6));
        return !orderDay.isBefore(rangeStart) &&
            !orderDay.isAfter(startOfToday);
      case DashboardDateRange.last30Days:
        final rangeStart = startOfToday.subtract(const Duration(days: 29));
        return !orderDay.isBefore(rangeStart) &&
            !orderDay.isAfter(startOfToday);
    }
  }

  String _formatOrderDate(DateTime? date) {
    if (date == null) {
      return 'Date unavailable';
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

    final monthLabel = months[date.month - 1];
    final twoDigitMinute = date.minute.toString().padLeft(2, '0');
    final hour12 = date.hour == 0
        ? 12
        : date.hour > 12
        ? date.hour - 12
        : date.hour;
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '$monthLabel ${date.day}, ${date.year} • $hour12:$twoDigitMinute $period';
  }

  void _showStationStatusOptions() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Station Status',
                  style: AppTextStyles.title.copyWith(fontSize: 20),
                ),
                const SizedBox(height: 10),
                _statusOptionTile(label: 'Open', isOpenValue: true),
                const SizedBox(height: 8),
                _statusOptionTile(label: 'Closed', isOpenValue: false),
                const SizedBox(height: 6),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _statusOptionTile({required String label, required bool isOpenValue}) {
    final isSelected = _isOpen == isOpenValue;
    return Material(
      color: isSelected
          ? AppColors.primaryBlue.withValues(alpha: 0.1)
          : AppColors.inputBackground,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          _updateStationStatus(isOpenValue);
          Navigator.of(context).pop();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(
                isOpenValue
                    ? Icons.check_circle_outline
                    : Icons.cancel_outlined,
                color: isSelected ? AppColors.primaryBlue : AppColors.textGrey,
              ),
              const SizedBox(width: 10),
              Text(
                label,
                style: AppTextStyles.subtitle.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: isSelected
                      ? AppColors.primaryBlue
                      : AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: _buildOrdersScreen(context),
    );
  }

  Widget _buildOrdersScreen(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _ordersStream(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];
        final docsInRange = docs
            .where(
              (doc) => _isWithinSelectedRange(_extractOrderDate(doc.data())),
            )
            .toList();

        final totalEarnings = docsInRange
            .where((doc) {
              final status = ((doc.data()['status'] as String?) ?? '')
                  .toUpperCase()
                  .trim();
              return status == 'DELIVERED' || status == 'DONE';
            })
            .fold<double>(
              0,
              (total, doc) => total + _extractOrderAmount(doc.data()),
            );

        final ratingValues = docsInRange
            .map((doc) => _extractOrderRating(doc.data()))
            .whereType<double>()
            .toList();

        final computedRating = ratingValues.isEmpty
            ? null
            : ratingValues.reduce((a, b) => a + b) / ratingValues.length;
        final effectiveRating = _profileRating ?? computedRating ?? 0;

        // Filter out completed/cancelled orders to keep the dashboard clean
        // or show them if the user explicitly wants history here.
        // For now, let's show all active orders + recently completed.
        final activeDocs = docsInRange.where((doc) {
          final status = ((doc.data()['status'] as String?) ?? '')
              .toUpperCase()
              .trim();
          return status != 'CANCELLED' && status != 'ARCHIVED';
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

        return Column(
          children: [
            _buildHeader(context),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard('Orders', '${activeDocs.length}'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildSummaryCard(
                      'Earnings',
                      '₱${totalEarnings.toStringAsFixed(0)}',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildSummaryCard(
                      'Rating',
                      effectiveRating.toStringAsFixed(1),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDateRangeSelector(),
                  const SizedBox(height: 14),
                  _buildSectionHeader(),
                ],
              ),
            ),
            Expanded(
              child: snapshot.connectionState == ConnectionState.waiting
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryBlue,
                      ),
                    )
                  : activeDocs.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        20,
                        16,
                        20,
                        MediaQuery.of(context).padding.bottom + 24,
                      ),
                      children: [_buildEmptyOrdersCard()],
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        20,
                        16,
                        20,
                        MediaQuery.of(context).padding.bottom + 24,
                      ),
                      itemCount: activeDocs.take(10).length,
                      separatorBuilder: (_, _) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        return _buildOrderCard(activeDocs[index]);
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSummaryCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: AppComponentStyles.elevatedCardDecoration(radius: 14),
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.title.copyWith(
              fontSize: 18,
              color: AppColors.primaryBlue,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.subtitle.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textGrey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return GradientPageHeader(
      title: _stationName,
      subtitle: 'Station Dashboard',
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
      trailing: InkWell(
        onTap: _isUpdatingStationStatus ? null : _showStationStatusOptions,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _isOpen
                ? Colors.white.withValues(alpha: 0.2)
                : const Color(0xFF475569).withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _isOpen
                  ? Colors.white.withValues(alpha: 0.3)
                  : const Color(0xFFCBD5E1).withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _isOpen
                      ? const Color(0xFF6EE7B7)
                      : const Color(0xFFFCA5A5),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                _isUpdatingStationStatus
                    ? 'UPDATING...'
                    : _isOpen
                    ? 'OPEN'
                    : 'CLOSED',
                style: AppTextStyles.buttonText.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Orders • ${_selectedRange.label}',
          style: AppTextStyles.title.copyWith(fontSize: 20),
        ),
        Row(
          children: [
            TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AllOrdersScreen()),
                );
              },
              child: Text(
                'View All',
                style: AppTextStyles.subtitle.copyWith(
                  color: AppColors.primaryBlue,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDateRangeSelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: DashboardDateRange.values.map((range) {
          final isSelected = _selectedRange == range;
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Material(
              color: isSelected
                  ? AppColors.primaryBlue.withValues(alpha: 0.12)
                  : AppColors.inputBackground,
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () {
                  if (_selectedRange == range) {
                    return;
                  }
                  setState(() => _selectedRange = range);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  child: Text(
                    range.label,
                    style: AppTextStyles.subtitle.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? AppColors.primaryBlue
                          : AppColors.textDark,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildOrderCard(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final customerName = (data['customerName'] as String?) ?? 'Customer';
    final status = ((data['status'] as String?) ?? '').toUpperCase().trim();
    final orderDate = _extractOrderDate(data);

    // Determine visual state based on status
    final isPending =
        status == 'PENDING' || status == 'PLACED' || status == 'PROCESSING';

    // Status Badge Color (Orange for new, Blue for active)
    final statusColor = isPending
        ? const Color(0xFFF97316)
        : AppColors.primaryBlue;
    final statusBgColor = isPending
        ? const Color(0xFFFFF3E0)
        : const Color(0xFFE6F7F6);

    // Button Logic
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

    // Handle phone number (new 'customerPhone', old 'contactNumber')
    final contactNumber =
        ((data['customerPhone'] ?? data['contactNumber']) as String?) ?? '-';

    // Handle Address (new 'deliveryAddress' map, old 'address' string)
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

    // Handle Summary (new 'details' single string, old 'itemSummary')
    final itemSummary =
        (data['details'] ?? data['itemSummary'] ?? 'Order details') as String;

    // Handle Tags (optional, extract from details if needed)
    final rawTags = (data['tags'] as List<dynamic>? ?? []);
    final List<String> tags;

    if (rawTags.isNotEmpty) {
      tags = rawTags.map((value) => value.toString()).toList();
    } else {
      // If no tags, try to split the summary string (e.g. "2 Containers • Purified • Refill Only")
      tags = itemSummary.contains('•')
          ? itemSummary.split('•').map((e) => e.trim()).toList()
          : [itemSummary];
    }

    // For display logic, use tags if available, otherwise just summary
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
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.schedule,
                            size: 14,
                            color: AppColors.iconColor,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              _formatOrderDate(orderDate),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.subtitle.copyWith(
                                fontSize: 12,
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

  Widget _buildEmptyOrdersCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: AppComponentStyles.elevatedCardDecoration(radius: 20),
      child: Text(
        'No orders found for ${_selectedRange.label.toLowerCase()}.',
        style: AppTextStyles.subtitle.copyWith(fontSize: 14),
      ),
    );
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
            ...data, // Pass all original data
            // Override or ensure these specific processed fields are also available if needed by logic
            'customerName': customerName,
            'address':
                address, // Ensure processed address is used if we want that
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
}

enum DashboardDateRange {
  today('Today'),
  last7Days('Last 7 Days'),
  last30Days('Last 30 Days');

  const DashboardDateRange(this.label);
  final String label;
}
