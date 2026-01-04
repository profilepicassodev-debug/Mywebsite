import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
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

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: NeonTheme.statCard(color),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: NeonTheme.iconContainer(color),
            child: Icon(icon, color: color, size: 28.sp),
          ),
          SizedBox(height: 12.h),
          Text(
            title,
            style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 4.h),
          Text(
            value,
            style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pendingOrders = _orders.where((o) => o['status'] == 'pending').length;
    final completedOrders = _orders.where((o) => o['status'] == 'completed').length;

    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text(
          'Supplement Order Form',
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.add_rounded, color: NeonTheme.neonGreen),
            onPressed: () => setState(() => _showForm = !_showForm),
          ),
        ],
      ),
      body: _loading
          ? Center(
              child: CircularProgressIndicator(color: NeonTheme.neonGreen),
            )
          : RefreshIndicator(
              onRefresh: _fetchOrders,
              color: NeonTheme.neonGreen,
              backgroundColor: NeonTheme.bgCard,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            title: 'Pending',
                            value: '$pendingOrders',
                            icon: Icons.pending_rounded,
                            color: NeonTheme.neonYellow,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: _buildStatCard(
                            title: 'Completed',
                            value: '$completedOrders',
                            icon: Icons.check_circle_rounded,
                            color: NeonTheme.neonGreen,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 24.h),
                    if (_showForm)
                      Container(
                        padding: EdgeInsets.all(20.w),
                        margin: EdgeInsets.only(bottom: 16.h),
                        decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonBlue),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'New Order',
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
                                  prefixIcon: Icon(Icons.medication_rounded),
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
                                        prefixIcon: Icon(Icons.numbers_rounded),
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
                                        prefixIcon: Icon(Icons.scale_rounded),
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
                                  prefixIcon: Icon(Icons.business_rounded),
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
                                  prefixIcon: Icon(Icons.priority_high_rounded, color: Colors.black),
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
                                    prefixIcon: Icon(Icons.calendar_today_rounded),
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
                                    prefixIcon: Icon(Icons.local_shipping_rounded),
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
                                  prefixIcon: Icon(Icons.note_rounded),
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
                    Text(
                      'Orders',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    if (_orders.isEmpty)
                      Container(
                        padding: EdgeInsets.all(40.w),
                        decoration: NeonTheme.modernCard(),
                        child: Column(
                          children: [
                            Icon(Icons.shopping_cart_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                            SizedBox(height: 16.h),
                            Text(
                              'No orders',
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: NeonTheme.textSecondary,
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

    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: NeonTheme.modernCard(accentColor: statusColor),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: NeonTheme.iconContainer(NeonTheme.neonGreen),
                child: Icon(Icons.medication_rounded, color: NeonTheme.neonGreen, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order['supplement_name'] ?? 'Unknown',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16.sp,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '${order['quantity'] ?? 0} ${order['unit'] ?? ''}',
                      style: TextStyle(
                        color: NeonTheme.textSecondary,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              Chip(
                label: Text(status.toUpperCase(), style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold)),
                backgroundColor: statusColor.withOpacity(0.2),
                labelStyle: TextStyle(color: statusColor),
                side: BorderSide(color: statusColor.withOpacity(0.5)),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(color: NeonTheme.bgCardLight),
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
              style: TextStyle(
                fontSize: 14.sp,
                color: NeonTheme.textSecondary,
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
          style: TextStyle(
            color: NeonTheme.textSecondary,
            fontSize: 11.sp,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13.sp,
            color: Colors.white,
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
