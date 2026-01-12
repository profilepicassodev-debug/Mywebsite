import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import 'package:intl/intl.dart';

class SupplementOrderFormPage extends StatefulWidget {
  const SupplementOrderFormPage({super.key});

  @override
  State<SupplementOrderFormPage> createState() => _SupplementOrderFormPageState();
}

class _SupplementOrderFormPageState extends State<SupplementOrderFormPage> {
  final apiService = api.ApiService();
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _orders = [];
  final _formKey = GlobalKey<FormState>();
  final _supplementNameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _unitController = TextEditingController();
  final _supplierController = TextEditingController();
  final _notesController = TextEditingController();
  String _priority = 'medium';
  DateTime? _orderDate;
  DateTime? _expectedDeliveryDate;

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    setState(() => _loading = true);
    try {
      final response = await apiService.get('/nutrition/supplement-orders');
      final data = apiService.handleResponse(response);
      List<Map<String, dynamic>> ordersList = [];
      if (data is Map<String, dynamic>) {
        final ordersData = data['data'];
        if (ordersData is List) {
          ordersList = (ordersData as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }
      setState(() {
        _orders = ordersList;
        _loading = false;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch orders');
      setState(() => _loading = false);
    }
  }

  Future<void> _createOrder() async {
    if (!_formKey.currentState!.validate()) return;
    if (_orderDate == null) {
      Get.snackbar('Error', 'Please select order date');
      return;
    }

    try {
      final response = await apiService.post(
        '/nutrition/supplement-orders',
        body: {
          'supplement_name': _supplementNameController.text,
          'quantity': int.tryParse(_quantityController.text) ?? 0,
          'unit': _unitController.text,
          'supplier': _supplierController.text,
          'priority': _priority,
          'order_date': _orderDate!.toIso8601String().split('T')[0],
          'expected_delivery_date': _expectedDeliveryDate?.toIso8601String().split('T')[0],
          'notes': _notesController.text,
        },
      );

      final result = apiService.handleResponse(response);
      if (result['success'] != false) {
        Get.snackbar('Success', 'Order created');
        setState(() {
          _showForm = false;
          _supplementNameController.clear();
          _quantityController.clear();
          _unitController.clear();
          _supplierController.clear();
          _notesController.clear();
          _orderDate = null;
          _expectedDeliveryDate = null;
        });
        _fetchOrders();
      } else {
        Get.snackbar('Error', 'Failed to create order');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to create order');
    }
  }


  @override
  Widget build(BuildContext context) {
    final pendingOrders = _orders.where((o) => o['status'] == 'pending').length;
    final completedOrders = _orders.where((o) => o['status'] == 'completed').length;

    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => setState(() => _showForm = !_showForm),
        backgroundColor: NeonTheme.neonGreen,
        icon: Icon(_showForm ? Icons.close_rounded : Icons.add_rounded, color: Colors.black),
        label: Text(
          _showForm ? 'Close Form' : 'New Order',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? Center(
                child: CircularProgressIndicator(color: NeonTheme.neonGreen),
              )
            : RefreshIndicator(
                onRefresh: _fetchOrders,
                color: NeonTheme.neonGreen,
                backgroundColor: NeonTheme.bgCard,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    // Aesthetic Header - Full Width (Member Design System Style)
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(12.w),
                              decoration: BoxDecoration(
                                color: NeonTheme.neonBlue.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.shopping_cart_rounded,
                                color: NeonTheme.neonBlue,
                                size: 28.sp,
                              ),
                            ),
                            SizedBox(width: 16.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'SUPPLEMENT ORDER FORM',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage supplement orders',
                                    style: NeonTheme.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Stats
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: Row(
                          children: [
                            Expanded(
                              child: PremiumStatCard(
                                title: 'Pending',
                                value: '$pendingOrders',
                                icon: Icons.pending_rounded,
                                accentColor: NeonTheme.neonYellow,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: PremiumStatCard(
                                title: 'Completed',
                                value: '$completedOrders',
                                icon: Icons.check_circle_rounded,
                                accentColor: NeonTheme.neonGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Form Section
                    if (_showForm)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                          child: PremiumCard(
                            padding: EdgeInsets.all(20.w),
                            borderRadius: 20.0,
                            accentColor: NeonTheme.neonBlue,
                            enableGlow: true,
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'Create Supplement Order',
                                    style: TextStyle(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(height: 20.h),
                                  TextFormField(
                                    controller: _supplementNameController,
                                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                    decoration: InputDecoration(
                                      labelText: 'Supplement Name *',
                                      hintText: 'Enter supplement name',
                                      prefixIcon: Icon(Icons.medication_rounded, size: 20.sp),
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12.r),
                                      ),
                                    ),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Please enter supplement name';
                                      }
                                      return null;
                                    },
                                  ),
                                  SizedBox(height: 16.h),
                                  Row(
                                    children: [
                                      Expanded(
                                        flex: 2,
                                        child: TextFormField(
                                          controller: _quantityController,
                                          style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                          keyboardType: TextInputType.number,
                                          decoration: InputDecoration(
                                            labelText: 'Quantity *',
                                            hintText: 'Enter quantity',
                                            prefixIcon: Icon(Icons.numbers_rounded, size: 20.sp),
                                            filled: true,
                                            fillColor: Colors.white,
                                            border: OutlineInputBorder(
                                              borderRadius: BorderRadius.circular(12.r),
                                            ),
                                          ),
                                          validator: (value) {
                                            if (value == null || value.isEmpty) {
                                              return 'Please enter quantity';
                                            }
                                            return null;
                                          },
                                        ),
                                      ),
                                      SizedBox(width: 12.w),
                                      Expanded(
                                        child: TextFormField(
                                          controller: _unitController,
                                          style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                          decoration: InputDecoration(
                                            labelText: 'Unit',
                                            hintText: 'e.g., bottles, boxes',
                                            prefixIcon: Icon(Icons.scale_rounded, size: 20.sp),
                                            filled: true,
                                            fillColor: Colors.white,
                                            border: OutlineInputBorder(
                                              borderRadius: BorderRadius.circular(12.r),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 16.h),
                                  TextFormField(
                                    controller: _supplierController,
                                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                    decoration: InputDecoration(
                                      labelText: 'Supplier *',
                                      hintText: 'Enter supplier name',
                                      prefixIcon: Icon(Icons.business_rounded, size: 20.sp),
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12.r),
                                      ),
                                    ),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Please enter supplier name';
                                      }
                                      return null;
                                    },
                                  ),
                                  SizedBox(height: 16.h),
                                  DropdownButtonFormField<String>(
                                    value: _priority,
                                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                    decoration: InputDecoration(
                                      labelText: 'Priority',
                                      prefixIcon: Icon(Icons.priority_high_rounded, color: Colors.black, size: 20.sp),
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12.r),
                                      ),
                                    ),
                                    dropdownColor: Colors.white,
                                    items: [
                                      DropdownMenuItem(value: 'low', child: Text('Low')),
                                      DropdownMenuItem(value: 'medium', child: Text('Medium')),
                                      DropdownMenuItem(value: 'high', child: Text('High')),
                                    ],
                                    onChanged: (value) => setState(() => _priority = value ?? 'medium'),
                                  ),
                                  SizedBox(height: 16.h),
                                  GestureDetector(
                                    onTap: () async {
                                      final date = await showDatePicker(
                                        context: context,
                                        initialDate: _orderDate ?? DateTime.now(),
                                        firstDate: DateTime.now(),
                                        lastDate: DateTime.now().add(Duration(days: 365)),
                                      );
                                      if (date != null) {
                                        setState(() => _orderDate = date);
                                      }
                                    },
                                    child: TextFormField(
                                      controller: TextEditingController(
                                        text: _orderDate != null
                                            ? DateFormat('yyyy-MM-dd').format(_orderDate!)
                                            : '',
                                      ),
                                      style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                      enabled: false,
                                      decoration: InputDecoration(
                                        labelText: 'Order Date *',
                                        hintText: 'Select date',
                                        prefixIcon: Icon(Icons.calendar_today_rounded, size: 20.sp),
                                        filled: true,
                                        fillColor: Colors.white,
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12.r),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 16.h),
                                  GestureDetector(
                                    onTap: () async {
                                      final date = await showDatePicker(
                                        context: context,
                                        initialDate: _expectedDeliveryDate ?? DateTime.now().add(Duration(days: 7)),
                                        firstDate: DateTime.now(),
                                        lastDate: DateTime.now().add(Duration(days: 365)),
                                      );
                                      if (date != null) {
                                        setState(() => _expectedDeliveryDate = date);
                                      }
                                    },
                                    child: TextFormField(
                                      controller: TextEditingController(
                                        text: _expectedDeliveryDate != null
                                            ? DateFormat('yyyy-MM-dd').format(_expectedDeliveryDate!)
                                            : '',
                                      ),
                                      style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                      enabled: false,
                                      decoration: InputDecoration(
                                        labelText: 'Expected Delivery Date',
                                        hintText: 'Select date',
                                        prefixIcon: Icon(Icons.local_shipping_rounded, size: 20.sp),
                                        filled: true,
                                        fillColor: Colors.white,
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12.r),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 16.h),
                                  TextFormField(
                                    controller: _notesController,
                                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                    maxLines: 3,
                                    decoration: InputDecoration(
                                      labelText: 'Notes',
                                      hintText: 'Enter notes',
                                      prefixIcon: Icon(Icons.note_rounded, size: 20.sp),
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12.r),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 20.h),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: _createOrder,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: NeonTheme.neonGreen,
                                            foregroundColor: Colors.black,
                                            padding: EdgeInsets.symmetric(vertical: 16.h),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12.r),
                                            ),
                                          ),
                                          child: Text('Submit Order', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                                        ),
                                      ),
                                      SizedBox(width: 12.w),
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: () => setState(() => _showForm = false),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: NeonTheme.bgCardLight,
                                            foregroundColor: Colors.white,
                                            padding: EdgeInsets.symmetric(vertical: 16.h),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12.r),
                                            ),
                                          ),
                                          child: Text('Cancel', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    // Orders List Section
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                        child: Text(
                          'ORDERS',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    // Orders List
                    _orders.isEmpty
                        ? SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                              child: PremiumCard(
                                padding: EdgeInsets.all(40.w),
                                borderRadius: 20.0,
                                accentColor: NeonTheme.neonBlue,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.shopping_cart_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                    SizedBox(height: 20.h),
                                    Text(
                                      'No orders',
                                      style: TextStyle(
                                        fontSize: 18.sp,
                                        fontWeight: FontWeight.w700,
                                        color: NeonTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                return Padding(
                                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                  child: _buildOrderCard(_orders[index]),
                                );
                              },
                              childCount: _orders.length,
                            ),
                          ),
                    // Bottom padding for FAB
                    SliverToBoxAdapter(child: SizedBox(height: 80.h)),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order) {
    final orderDate = order['order_date'] != null
        ? DateTime.tryParse(order['order_date'].toString())
        : null;
    final deliveryDate = order['expected_delivery_date'] != null
        ? DateTime.tryParse(order['expected_delivery_date'].toString())
        : null;
    final status = order['status'] ?? 'pending';

    Color statusColor = NeonTheme.neonYellow;
    if (status == 'completed') {
      statusColor = NeonTheme.neonGreen;
    } else if (status == 'cancelled') {
      statusColor = NeonTheme.neonRed;
    }

    String subtitle = '${order['quantity'] ?? 0} ${order['unit'] ?? ''}';
    if (orderDate != null) {
      subtitle += ' • ${DateFormat('dd MMM yyyy').format(orderDate)}';
    }

    return PremiumListCard(
      title: order['supplement_name'] ?? 'Unknown',
      subtitle: subtitle,
      trailing: status.toUpperCase(),
      leadingIcon: Icons.medication_rounded,
      accentColor: statusColor,
      padding: EdgeInsets.all(20.w),
    );
  }

  @override
  void dispose() {
    _supplementNameController.dispose();
    _quantityController.dispose();
    _unitController.dispose();
    _supplierController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}
