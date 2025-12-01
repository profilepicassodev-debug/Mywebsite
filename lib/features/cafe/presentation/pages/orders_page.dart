import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  final ApiService _apiService = ApiService();
  List<Map<String, dynamic>> _orders = [];
  List<Map<String, dynamic>> _filteredOrders = [];
  bool _loading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    setState(() => _loading = true);
    try {
      final response = await _apiService.get('/cafe/orders');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final ordersList = List<Map<String, dynamic>>.from(data is List ? data : (data['data'] ?? []));
        setState(() {
          _orders = ordersList;
          _filteredOrders = ordersList;
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch orders');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredOrders = _orders;
      } else {
        _filteredOrders = _orders.where((order) {
          final orderId = (order['id'] ?? '').toString().toLowerCase();
          final memberName = (order['member_name'] ?? '').toString().toLowerCase();
          final total = (order['total'] ?? '').toString().toLowerCase();
          final searchLower = query.toLowerCase();
          return orderId.contains(searchLower) || memberName.contains(searchLower) || total.contains(searchLower);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Orders',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.pureBlack),
          onPressed: () => Get.back(),
        ),
      ),
      body: _loading
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: GlassTextField(
                    controller: TextEditingController(text: _searchQuery),
                    hintText: 'Search orders...',
                    prefixIcon: Icons.search,
                    onChanged: _onSearchChanged,
                  ),
                ),
                Expanded(
                  child: _filteredOrders.isEmpty
                      ? Center(
                          child: GlassCard.strong(
                            padding: EdgeInsets.all(40.w),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.shopping_cart_outlined, size: 64.sp, color: AppTheme.mediumGray),
                                SizedBox(height: 16.h),
                                Text(
                                  'No orders found',
                                  style: AppTheme.titleMedium.copyWith(
                                    color: AppTheme.darkGray,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchOrders,
                          color: AppTheme.primaryBlue,
                          child: ListView.builder(
                            itemCount: _filteredOrders.length,
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            itemBuilder: (context, index) {
                              return _buildOrderCard(_filteredOrders[index]);
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order) {
    return GlassCard.strong(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryBlue.withValues(alpha: 0.3),
                  AppTheme.primaryBlue.withValues(alpha: 0.1),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.shopping_cart, color: AppTheme.primaryBlue, size: 24.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Order #${order['id'] ?? 'N/A'}',
                  style: AppTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 16.sp,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Member: ${order['member_name'] ?? 'N/A'}',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.darkGray,
                    fontSize: 12.sp,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Total: ₹${order['total'] ?? '0'}',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.darkGray,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
          GlassBadge(
            label: order['status'] ?? 'pending',
            variant: order['status'] == 'completed'
                ? BadgeVariant.success
                : order['status'] == 'pending'
                    ? BadgeVariant.warning
                    : BadgeVariant.error,
          ),
        ],
      ),
    );
  }
}
