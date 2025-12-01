import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';

class MerchandisingPage extends StatefulWidget {
  const MerchandisingPage({super.key});

  @override
  State<MerchandisingPage> createState() => _MerchandisingPageState();
}

class _MerchandisingPageState extends State<MerchandisingPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _items = [];
  List<Map<String, dynamic>> _sales = [];
  String _activeTab = 'items'; // items, sales, stock
  final _formKey = GlobalKey<FormState>();
  final _itemNameController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockQuantityController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _itemType = 't-shirt';

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _loading = true);
    try {
      final itemsResponse = await _apiService.get('/accountant/merchandise');
      final salesResponse = await _apiService.get('/accountant/merchandise/sales');

      if (itemsResponse.statusCode == 200) {
        final data = json.decode(itemsResponse.body);
        setState(() {
          _items = List<Map<String, dynamic>>.from(data['data'] ?? data ?? []);
        });
      }
      if (salesResponse.statusCode == 200) {
        final data = json.decode(salesResponse.body);
        setState(() {
          _sales = List<Map<String, dynamic>>.from(data['data'] ?? data ?? []);
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch data');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _createItem() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final response = await _apiService.post(
        '/accountant/merchandise',
        body: {
          'item_name': _itemNameController.text,
          'item_type': _itemType,
          'price': _priceController.text,
          'stock_quantity': _stockQuantityController.text,
          'description': _descriptionController.text,
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Item created');
        setState(() {
          _showForm = false;
          _itemNameController.clear();
          _priceController.clear();
          _stockQuantityController.clear();
          _descriptionController.clear();
        });
        _fetchData();
      } else {
        Get.snackbar('Error', 'Failed to create item');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to create item');
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalRevenue = _sales.fold<double>(0, (sum, s) => sum + (double.tryParse(s['total_amount']?.toString() ?? '0') ?? 0));
    final lowStockItems = _items.where((item) {
      final stock = int.tryParse(item['stock_quantity']?.toString() ?? '0') ?? 0;
      return stock < 10;
    }).length;

    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Merchandising',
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
                      _buildTab('items', 'Items'),
                      SizedBox(width: 8.w),
                      _buildTab('sales', 'Sales'),
                      SizedBox(width: 8.w),
                      _buildTab('stock', 'Stock'),
                    ],
                  ),
                  SizedBox(height: 24.h),
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'Total Revenue',
                          value: '₹${totalRevenue.toStringAsFixed(0)}',
                          icon: Icons.currency_rupee,
                          color: AppTheme.success,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: StatCard(
                          title: 'Low Stock',
                          value: '$lowStockItems',
                          icon: Icons.warning,
                          color: AppTheme.warning,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24.h),
                  if (_showForm && _activeTab == 'items')
                    GlassCard.strong(
                      padding: EdgeInsets.all(20.w),
                      margin: EdgeInsets.only(bottom: 16.h),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Add Item',
                              style: AppTheme.titleLarge.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            GlassTextField(
                              label: 'Item Name *',
                              controller: _itemNameController,
                              hintText: 'Enter item name',
                              prefixIcon: Icons.shopping_bag,
                            ),
                            SizedBox(height: 16.h),
                            DropdownButtonFormField<String>(
                              value: _itemType,
                              decoration: InputDecoration(
                                labelText: 'Item Type',
                                prefixIcon: Icon(Icons.category),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              items: [
                                DropdownMenuItem(value: 't-shirt', child: Text('T-Shirt')),
                                DropdownMenuItem(value: 'bag', child: Text('Bag')),
                                DropdownMenuItem(value: 'water_bottle', child: Text('Water Bottle')),
                                DropdownMenuItem(value: 'supplement', child: Text('Supplement')),
                              ],
                              onChanged: (value) => setState(() => _itemType = value ?? 't-shirt'),
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Price (₹) *',
                              controller: _priceController,
                              hintText: 'Enter price',
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.currency_rupee,
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Stock Quantity *',
                              controller: _stockQuantityController,
                              hintText: 'Enter stock quantity',
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.inventory,
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Description',
                              controller: _descriptionController,
                              hintText: 'Enter description',
                              prefixIcon: Icons.description,
                              maxLines: 3,
                            ),
                            SizedBox(height: 20.h),
                            Row(
                              children: [
                                Expanded(
                                  child: GlassButton.primary(
                                    label: 'Create',
                                    onPressed: _createItem,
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
                    _activeTab == 'items' ? 'Items' : _activeTab == 'sales' ? 'Sales' : 'Stock',
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (_activeTab == 'items')
                    _items.isEmpty
                        ? GlassCard.strong(
                            padding: EdgeInsets.all(40.w),
                            child: Column(
                              children: [
                                Icon(Icons.shopping_bag_outlined, size: 64.sp, color: AppTheme.mediumGray),
                                SizedBox(height: 16.h),
                                Text(
                                  'No items',
                                  style: AppTheme.titleMedium.copyWith(
                                    color: AppTheme.darkGray,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ..._items.map((item) => _buildItemCard(item))
                  else if (_activeTab == 'sales')
                    _sales.isEmpty
                        ? GlassCard.strong(
                            padding: EdgeInsets.all(40.w),
                            child: Column(
                              children: [
                                Icon(Icons.receipt_outlined, size: 64.sp, color: AppTheme.mediumGray),
                                SizedBox(height: 16.h),
                                Text(
                                  'No sales',
                                  style: AppTheme.titleMedium.copyWith(
                                    color: AppTheme.darkGray,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ..._sales.map((sale) => _buildSaleCard(sale))
                  else
                    _items.isEmpty
                        ? GlassCard.strong(
                            padding: EdgeInsets.all(40.w),
                            child: Column(
                              children: [
                                Icon(Icons.inventory_2_outlined, size: 64.sp, color: AppTheme.mediumGray),
                                SizedBox(height: 16.h),
                                Text(
                                  'No stock',
                                  style: AppTheme.titleMedium.copyWith(
                                    color: AppTheme.darkGray,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ..._items.map((item) => _buildStockCard(item)),
                ],
              ),
            ),
    );
  }

  Widget _buildTab(String tab, String label) {
    final isSelected = _activeTab == tab;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _activeTab = tab),
        child: GlassCard(
          padding: EdgeInsets.all(16.w),
          child: Text(
            label,
            style: AppTheme.labelLarge.copyWith(
              color: isSelected ? AppTheme.primaryBlue : AppTheme.darkGray,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              fontSize: 14.sp,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget _buildItemCard(Map<String, dynamic> item) {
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
            child: Icon(Icons.shopping_bag, color: AppTheme.primaryBlue, size: 24.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['item_name'] ?? 'Unknown',
                  style: AppTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 16.sp,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  '${item['item_type'] ?? 'N/A'} - ₹${item['price'] ?? '0'}',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.darkGray,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
          Text(
            'Stock: ${item['stock_quantity'] ?? '0'}',
            style: AppTheme.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 14.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaleCard(Map<String, dynamic> sale) {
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
                child: Icon(Icons.receipt, color: AppTheme.success, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sale['item_name'] ?? 'Unknown',
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Qty: ${sale['quantity'] ?? '0'}',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.darkGray,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '₹${sale['total_amount'] ?? '0'}',
                style: AppTheme.titleMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 18.sp,
                  color: AppTheme.success,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStockCard(Map<String, dynamic> item) {
    final stock = int.tryParse(item['stock_quantity']?.toString() ?? '0') ?? 0;
    final isLowStock = stock < 10;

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
                  (isLowStock ? AppTheme.warning : AppTheme.primaryBlue).withValues(alpha: 0.3),
                  (isLowStock ? AppTheme.warning : AppTheme.primaryBlue).withValues(alpha: 0.1),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.inventory_2,
              color: isLowStock ? AppTheme.warning : AppTheme.primaryBlue,
              size: 24.sp,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['item_name'] ?? 'Unknown',
                  style: AppTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 16.sp,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  item['item_type'] ?? 'N/A',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.darkGray,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
          if (isLowStock)
            GlassBadge(
              label: 'Low Stock',
              variant: BadgeVariant.warning,
            )
          else
            Text(
              '${stock}',
              style: AppTheme.titleMedium.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 18.sp,
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _itemNameController.dispose();
    _priceController.dispose();
    _stockQuantityController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}

