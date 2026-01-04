import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import 'package:intl/intl.dart';

class MerchandisingPage extends StatefulWidget {
  const MerchandisingPage({super.key});

  @override
  State<MerchandisingPage> createState() => _MerchandisingPageState();
}

class _MerchandisingPageState extends State<MerchandisingPage> {
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _items = [];
  List<Map<String, dynamic>> _sales = [];
  String _activeTab = 'items';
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

  @override
  void dispose() {
    _itemNameController.dispose();
    _priceController.dispose();
    _stockQuantityController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _fetchData() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching merchandising data...');
      final itemsResponse = await api.operationsApi.getMerchandiseItems();
      final salesResponse = await api.operationsApi.getMerchandiseSales();
      print('✅ Merchandise items response: ${itemsResponse.runtimeType}');
      print('✅ Merchandise sales response: ${salesResponse.runtimeType}');

      List<Map<String, dynamic>> itemsList = [];
      if (itemsResponse is List) {
        itemsList = List<Map<String, dynamic>>.from(itemsResponse.map((e) => e as Map<String, dynamic>));
      } else if (itemsResponse is Map) {
        final data = (itemsResponse as Map)['data'];
        if (data is List) {
          itemsList = List<Map<String, dynamic>>.from(data.map((e) => e as Map<String, dynamic>));
        }
      }

      List<Map<String, dynamic>> salesList = [];
      if (salesResponse is List) {
        salesList = List<Map<String, dynamic>>.from(salesResponse.map((e) => e as Map<String, dynamic>));
      } else if (salesResponse is Map) {
        final data = (salesResponse as Map)['data'];
        if (data is List) {
          salesList = List<Map<String, dynamic>>.from(data.map((e) => e as Map<String, dynamic>));
        }
      }

      print('✅ Parsed ${itemsList.length} items and ${salesList.length} sales');
      setState(() {
        _items = itemsList;
        _sales = salesList;
        _loading = false;
      });
    } catch (e) {
      print('❌ Error fetching merchandising data: $e');
      Get.snackbar('Error', 'Failed to fetch data: ${e.toString()}');
      setState(() => _loading = false);
    }
  }

  Future<void> _createItem() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final payload = {
        'item_name': _itemNameController.text,
        'item_type': _itemType,
        'price': _priceController.text,
        'stock_quantity': _stockQuantityController.text,
        'description': _descriptionController.text,
      };
      print('📤 Creating merchandise item: $payload');
      await api.operationsApi.createMerchandiseItem(payload);
      Get.snackbar('Success', 'Item created successfully');
      setState(() {
        _showForm = false;
        _itemNameController.clear();
        _priceController.clear();
        _stockQuantityController.clear();
        _descriptionController.clear();
      });
      _fetchData();
    } catch (e) {
      print('❌ Error creating merchandise item: $e');
      Get.snackbar('Error', 'Failed to create item: ${e.toString()}');
    }
  }

  double _getNumericValue(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  @override
  Widget build(BuildContext context) {
    final totalRevenue = _sales.fold<double>(0, (sum, s) {
      return sum + _getNumericValue(s['total_amount'] ?? s['amount']);
    });
    final lowStockItems = _items.where((item) {
      final stock = (_getNumericValue(item['stock_quantity'] ?? item['stock'])).toInt();
      return stock < 10;
    }).length;

    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text('Merchandising', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(_showForm ? Icons.close_rounded : Icons.add_rounded, color: Colors.white),
            onPressed: () => setState(() => _showForm = !_showForm),
          ),
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: _fetchData,
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonOrange))
          : RefreshIndicator(
              onRefresh: _fetchData,
              color: NeonTheme.neonOrange,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(NeonTheme.spacingLG),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: _buildTab('items', 'Items')),
                        SizedBox(width: NeonTheme.spacingSM),
                        Expanded(child: _buildTab('sales', 'Sales')),
                        SizedBox(width: NeonTheme.spacingSM),
                        Expanded(child: _buildTab('stock', 'Stock')),
                      ],
                    ),
                    SizedBox(height: NeonTheme.spacingXL),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            'Total Revenue',
                            '₹${totalRevenue.toStringAsFixed(0)}',
                            Icons.currency_rupee_rounded,
                            NeonTheme.neonGreen,
                          ),
                        ),
                        SizedBox(width: NeonTheme.spacingMD),
                        Expanded(
                          child: _buildStatCard(
                            'Low Stock',
                            '$lowStockItems',
                            Icons.warning_rounded,
                            NeonTheme.warning,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: NeonTheme.spacingXL),
                    if (_showForm && _activeTab == 'items')
                      Container(
                        padding: EdgeInsets.all(NeonTheme.spacingXL),
                        margin: EdgeInsets.only(bottom: NeonTheme.spacingLG),
                        decoration: BoxDecoration(
                          color: NeonTheme.bgCard,
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(color: NeonTheme.bgCardLight, width: 1),
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Add Item', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                              SizedBox(height: NeonTheme.spacingXL),
                              TextFormField(
                                controller: _itemNameController,
                                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                                style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                                decoration: InputDecoration(
                                  labelText: 'Item Name *',
                                  labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                  prefixIcon: Icon(Icons.shopping_bag_rounded, color: NeonTheme.neonOrange),
                                  filled: true,
                                  fillColor: Colors.white.withOpacity(0.95),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide.none),
                                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide(color: NeonTheme.neonGreen, width: 2)),
                                  contentPadding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingXL, vertical: NeonTheme.spacingLG),
                                ),
                              ),
                              SizedBox(height: NeonTheme.spacingLG),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.95),
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                                child: DropdownButtonFormField<String>(
                                  value: _itemType,
                                  decoration: InputDecoration(
                                    labelText: 'Item Type',
                                    labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                    prefixIcon: Icon(Icons.category_rounded, color: NeonTheme.neonOrange),
                                    border: InputBorder.none,
                                  ),
                                  dropdownColor: Colors.white,
                                  style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                                  items: const [
                                    DropdownMenuItem(value: 't-shirt', child: Text('T-Shirt')),
                                    DropdownMenuItem(value: 'bag', child: Text('Bag')),
                                    DropdownMenuItem(value: 'water_bottle', child: Text('Water Bottle')),
                                    DropdownMenuItem(value: 'supplement', child: Text('Supplement')),
                                  ],
                                  onChanged: (value) => setState(() => _itemType = value ?? 't-shirt'),
                                ),
                              ),
                              SizedBox(height: NeonTheme.spacingLG),
                              TextFormField(
                                controller: _priceController,
                                keyboardType: TextInputType.number,
                                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                                style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                                decoration: InputDecoration(
                                  labelText: 'Price (₹) *',
                                  labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                  prefixIcon: Icon(Icons.currency_rupee_rounded, color: NeonTheme.neonOrange),
                                  filled: true,
                                  fillColor: Colors.white.withOpacity(0.95),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide.none),
                                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide(color: NeonTheme.neonGreen, width: 2)),
                                  contentPadding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingXL, vertical: NeonTheme.spacingLG),
                                ),
                              ),
                              SizedBox(height: NeonTheme.spacingLG),
                              TextFormField(
                                controller: _stockQuantityController,
                                keyboardType: TextInputType.number,
                                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                                style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                                decoration: InputDecoration(
                                  labelText: 'Stock Quantity *',
                                  labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                  prefixIcon: Icon(Icons.inventory_2_rounded, color: NeonTheme.neonOrange),
                                  filled: true,
                                  fillColor: Colors.white.withOpacity(0.95),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide.none),
                                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide(color: NeonTheme.neonGreen, width: 2)),
                                  contentPadding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingXL, vertical: NeonTheme.spacingLG),
                                ),
                              ),
                              SizedBox(height: NeonTheme.spacingLG),
                              TextFormField(
                                controller: _descriptionController,
                                maxLines: 3,
                                style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                                decoration: InputDecoration(
                                  labelText: 'Description',
                                  labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                  prefixIcon: Icon(Icons.description_rounded, color: NeonTheme.neonOrange),
                                  filled: true,
                                  fillColor: Colors.white.withOpacity(0.95),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide.none),
                                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide(color: NeonTheme.neonGreen, width: 2)),
                                  contentPadding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingXL, vertical: NeonTheme.spacingLG),
                                ),
                              ),
                              SizedBox(height: NeonTheme.spacing2XL),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: _createItem,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: NeonTheme.neonOrange,
                                        padding: EdgeInsets.symmetric(vertical: NeonTheme.spacingLG),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                                        elevation: 0,
                                      ),
                                      child: Text('Create', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.black)),
                                    ),
                                  ),
                                  SizedBox(width: NeonTheme.spacingMD),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => setState(() => _showForm = false),
                                      style: OutlinedButton.styleFrom(
                                        side: BorderSide(color: NeonTheme.textSecondary),
                                        padding: EdgeInsets.symmetric(vertical: NeonTheme.spacingLG),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                                      ),
                                      child: Text('Cancel', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white)),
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
                      style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    SizedBox(height: NeonTheme.spacingMD),
                    if (_activeTab == 'items')
                      _items.isEmpty
                          ? _buildEmptyState(Icons.shopping_bag_outlined, 'No items')
                          : Column(children: _items.map((item) => _buildItemCard(item)).toList())
                    else if (_activeTab == 'sales')
                      _sales.isEmpty
                          ? _buildEmptyState(Icons.receipt_long_outlined, 'No sales')
                          : Column(children: _sales.map((sale) => _buildSaleCard(sale)).toList())
                    else
                      _items.isEmpty
                          ? _buildEmptyState(Icons.inventory_2_outlined, 'No stock')
                          : Column(children: _items.map((item) => _buildStockCard(item)).toList()),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(icon, color: color, size: 20.sp),
          ),
          SizedBox(height: 12.h),
          Text(
            value,
            style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          SizedBox(height: 4.h),
          Text(
            title,
            style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String tab, String label) {
    final isSelected = _activeTab == tab;
    return GestureDetector(
      onTap: () => setState(() => _activeTab = tab),
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: isSelected ? NeonTheme.neonOrange : NeonTheme.bgCard,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? NeonTheme.neonOrange : NeonTheme.bgCardLight,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.black : Colors.white,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildEmptyState(IconData icon, String message) {
    return Container(
      padding: EdgeInsets.all(40.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(icon, size: 64.sp, color: NeonTheme.textSecondary),
                              SizedBox(height: NeonTheme.spacingLG),
            Text(
              message,
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600, color: NeonTheme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemCard(Map<String, dynamic> item) {
    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: NeonTheme.bgCardLight, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 56.w,
            height: 56.w,
            decoration: BoxDecoration(
              color: NeonTheme.neonOrange.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(Icons.shopping_bag_rounded, color: NeonTheme.neonOrange, size: 28.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['item_name'] ?? 'Unknown',
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                SizedBox(height: 6.h),
                Text(
                  '${item['item_type'] ?? 'N/A'} - ₹${item['price'] ?? '0'}',
                  style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                ),
              ],
            ),
          ),
          Text(
            'Stock: ${item['stock_quantity'] ?? item['stock'] ?? '0'}',
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildSaleCard(Map<String, dynamic> sale) {
    final amount = _getNumericValue(sale['total_amount'] ?? sale['amount']);
    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: NeonTheme.neonGreen.withOpacity(0.2), width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 56.w,
            height: 56.w,
            decoration: BoxDecoration(
              color: NeonTheme.neonGreen.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(Icons.receipt_long_rounded, color: NeonTheme.neonGreen, size: 28.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sale['item_name'] ?? 'Unknown',
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                SizedBox(height: 6.h),
                Text(
                  'Qty: ${sale['quantity'] ?? '0'}',
                  style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                ),
              ],
            ),
          ),
          Text(
            '₹${amount.toStringAsFixed(2)}',
            style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: NeonTheme.neonGreen),
          ),
        ],
      ),
    );
  }

  Widget _buildStockCard(Map<String, dynamic> item) {
    final stock = (_getNumericValue(item['stock_quantity'] ?? item['stock'])).toInt();
    final isLowStock = stock < 10;
    final stockColor = isLowStock ? NeonTheme.warning : NeonTheme.neonOrange;

    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: stockColor.withOpacity(0.2), width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 56.w,
            height: 56.w,
            decoration: BoxDecoration(
              color: stockColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(Icons.inventory_2_rounded, color: stockColor, size: 28.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['item_name'] ?? 'Unknown',
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                SizedBox(height: 6.h),
                Text(
                  item['item_type'] ?? 'N/A',
                  style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                ),
              ],
            ),
          ),
          if (isLowStock)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: NeonTheme.warning.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                'LOW STOCK',
                style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: NeonTheme.warning),
              ),
            )
          else
            Text(
              '$stock',
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white),
            ),
        ],
      ),
    );
  }
}
