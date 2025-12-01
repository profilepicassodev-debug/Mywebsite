import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

class SupplementOrderFormPage extends StatefulWidget {
  const SupplementOrderFormPage({super.key});

  @override
  State<SupplementOrderFormPage> createState() => _SupplementOrderFormPageState();
}

class _SupplementOrderFormPageState extends State<SupplementOrderFormPage> {
  final ApiService _apiService = ApiService();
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
      final response = await _apiService.get('/nutritionist/supplement-orders');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _orders = List<Map<String, dynamic>>.from(
            data['data'] ?? data ?? [],
          );
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch orders');
    } finally {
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
      final response = await _apiService.post(
        '/nutritionist/supplement-orders',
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

      if (response.statusCode == 200) {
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

    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Supplement Order Form',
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
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: AppTheme.primaryBlue),
            onPressed: () => setState(() => _showForm = !_showForm),
          ),
        ],
      ),
      body: _loading
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'Pending',
                          value: '$pendingOrders',
                          icon: Icons.pending,
                          color: AppTheme.warning,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: StatCard(
                          title: 'Completed',
                          value: '$completedOrders',
                          icon: Icons.check_circle,
                          color: AppTheme.success,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24.h),
                  if (_showForm)
                    GlassCard.strong(
                      padding: EdgeInsets.all(20.w),
                      margin: EdgeInsets.only(bottom: 16.h),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'New Order',
                              style: AppTheme.titleLarge.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            GlassTextField(
                              label: 'Supplement Name *',
                              controller: _supplementNameController,
                              hintText: 'Enter supplement name',
                              prefixIcon: Icons.medication,
                            ),
                            SizedBox(height: 16.h),
                            Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: GlassTextField(
                                    label: 'Quantity *',
                                    controller: _quantityController,
                                    hintText: 'Enter quantity',
                                    prefixIcon: Icons.numbers,
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: GlassTextField(
                                    label: 'Unit',
                                    controller: _unitController,
                                    hintText: 'e.g., bottles, boxes',
                                    prefixIcon: Icons.scale,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Supplier *',
                              controller: _supplierController,
                              hintText: 'Enter supplier name',
                              prefixIcon: Icons.business,
                            ),
                            SizedBox(height: 16.h),
                            DropdownButtonFormField<String>(
                              value: _priority,
                              decoration: InputDecoration(
                                labelText: 'Priority',
                                prefixIcon: Icon(Icons.priority_high),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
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
                              child: GlassTextField(
                                label: 'Order Date *',
                                controller: TextEditingController(
                                  text: _orderDate != null
                                      ? DateFormat('yyyy-MM-dd').format(_orderDate!)
                                      : '',
                                ),
                                hintText: 'Select date',
                                prefixIcon: Icons.calendar_today,
                                enabled: false,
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
                              child: GlassTextField(
                                label: 'Expected Delivery Date',
                                controller: TextEditingController(
                                  text: _expectedDeliveryDate != null
                                      ? DateFormat('yyyy-MM-dd').format(_expectedDeliveryDate!)
                                      : '',
                                ),
                                hintText: 'Select date',
                                prefixIcon: Icons.local_shipping,
                                enabled: false,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Notes',
                              controller: _notesController,
                              hintText: 'Enter notes',
                              prefixIcon: Icons.note,
                              maxLines: 3,
                            ),
                            SizedBox(height: 20.h),
                            Row(
                              children: [
                                Expanded(
                                  child: GlassButton.primary(
                                    label: 'Submit Order',
                                    onPressed: _createOrder,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: GlassButton.secondary(
                                    label: 'Cancel',
                                    onPressed: () => setState(() => _showForm = false),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  Text(
                    'Orders',
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (_orders.isEmpty)
                    GlassCard.strong(
                      padding: EdgeInsets.all(40.w),
                      child: Column(
                        children: [
                          Icon(Icons.shopping_cart_outlined, size: 64.sp, color: AppTheme.mediumGray),
                          SizedBox(height: 16.h),
                          Text(
                            'No orders',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.darkGray,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._orders.map((order) => _buildOrderCard(order)),
                ],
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

    return GlassCard.strong(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.success.withValues(alpha: 0.3),
                      AppTheme.success.withValues(alpha: 0.1),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.medication, color: AppTheme.success, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order['supplement_name'] ?? 'Unknown',
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '${order['quantity'] ?? 0} ${order['unit'] ?? ''}',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.darkGray,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              GlassBadge(
                label: status.toUpperCase(),
                variant: status == 'completed'
                    ? BadgeVariant.success
                    : status == 'cancelled'
                        ? BadgeVariant.error
                        : BadgeVariant.warning,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoItem('Supplier', order['supplier'] ?? 'N/A'),
              _buildInfoItem('Order Date', orderDate != null
                  ? DateFormat('dd MMM yyyy').format(orderDate)
                  : 'N/A'),
            ],
          ),
          if (deliveryDate != null) ...[
            SizedBox(height: 8.h),
            _buildInfoItem('Expected Delivery', DateFormat('dd MMM yyyy').format(deliveryDate)),
          ],
          if (order['notes'] != null && order['notes'].toString().isNotEmpty) ...[
            SizedBox(height: 12.h),
            Text(
              'Notes: ${order['notes']}',
              style: AppTheme.bodyMedium.copyWith(
                fontSize: 14.sp,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.labelSmall.copyWith(
            color: AppTheme.mediumGray,
            fontSize: 11.sp,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: AppTheme.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 13.sp,
          ),
        ),
      ],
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

