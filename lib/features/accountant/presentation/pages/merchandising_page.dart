import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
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
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonOrange))
            : RefreshIndicator(
                onRefresh: _fetchData,
                color: NeonTheme.neonOrange,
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
                                color: NeonTheme.neonOrange.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.shopping_bag_rounded,
                                color: NeonTheme.neonOrange,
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
                                    'MERCHANDISING',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage merchandise items and sales',
                                    style: NeonTheme.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(_showForm ? Icons.close_rounded : Icons.add_rounded, color: NeonTheme.neonOrange),
                              onPressed: () => setState(() => _showForm = !_showForm),
                              tooltip: _showForm ? 'Close form' : 'Add item',
                            ),
                            IconButton(
                              icon: Icon(Icons.refresh_rounded, color: NeonTheme.neonOrange),
                              onPressed: _fetchData,
                              tooltip: 'Refresh',
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Tabs
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: Row(
                          children: [
                            Expanded(child: _buildTab('items', 'Items')),
                            SizedBox(width: 8.w),
                            Expanded(child: _buildTab('sales', 'Sales')),
                            SizedBox(width: 8.w),
                            Expanded(child: _buildTab('stock', 'Stock')),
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
                                title: 'Total Revenue',
                                value: '₹${totalRevenue.toStringAsFixed(0)}',
                                icon: Icons.currency_rupee_rounded,
                                accentColor: NeonTheme.neonGreen,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: PremiumStatCard(
                                title: 'Low Stock',
                                value: '$lowStockItems',
                                icon: Icons.warning_rounded,
                                accentColor: NeonTheme.warning,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Form Section
                    if (_showForm && _activeTab == 'items')
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                          child: PremiumCard(
                            padding: EdgeInsets.all(20.w),
                            borderRadius: 20.0,
                            accentColor: NeonTheme.neonOrange,
                            enableGlow: true,
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Add Item',
                                    style: TextStyle(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(height: 20.h),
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
                                      items: [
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
                                  SizedBox(height: 20.h),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: _createItem,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: NeonTheme.neonOrange,
                                            foregroundColor: Colors.black,
                                            padding: EdgeInsets.symmetric(vertical: 16.h),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                                            elevation: 0,
                                          ),
                                          child: Text('Create', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                                        ),
                                      ),
                                      SizedBox(width: 12.w),
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: () => setState(() => _showForm = false),
                                          style: OutlinedButton.styleFrom(
                                            side: BorderSide(color: NeonTheme.textSecondary),
                                            foregroundColor: Colors.white,
                                            padding: EdgeInsets.symmetric(vertical: 16.h),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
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
                    // Section Title
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                        child: Text(
                          _activeTab == 'items' ? 'ITEMS' : _activeTab == 'sales' ? 'SALES' : 'STOCK',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    // Items/Sales/Stock List
                    if (_activeTab == 'items')
                      _items.isEmpty
                          ? SliverFillRemaining(
                              child: Center(
                                child: Padding(
                                  padding: EdgeInsets.all(40.w),
                                  child: PremiumCard(
                                    padding: EdgeInsets.all(40.w),
                                    borderRadius: 20.0,
                                    accentColor: NeonTheme.neonOrange,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.shopping_bag_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                        SizedBox(height: 20.h),
                                        Text(
                                          'No items',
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
                              ),
                            )
                          : SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  return Padding(
                                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                    child: _buildItemCard(_items[index]),
                                  );
                                },
                                childCount: _items.length,
                              ),
                            )
                    else if (_activeTab == 'sales')
                      _sales.isEmpty
                          ? SliverFillRemaining(
                              child: Center(
                                child: Padding(
                                  padding: EdgeInsets.all(40.w),
                                  child: PremiumCard(
                                    padding: EdgeInsets.all(40.w),
                                    borderRadius: 20.0,
                                    accentColor: NeonTheme.neonGreen,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.receipt_long_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                        SizedBox(height: 20.h),
                                        Text(
                                          'No sales',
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
                              ),
                            )
                          : SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  return Padding(
                                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                    child: _buildSaleCard(_sales[index]),
                                  );
                                },
                                childCount: _sales.length,
                              ),
                            )
                    else
                      _items.isEmpty
                          ? SliverFillRemaining(
                              child: Center(
                                child: Padding(
                                  padding: EdgeInsets.all(40.w),
                                  child: PremiumCard(
                                    padding: EdgeInsets.all(40.w),
                                    borderRadius: 20.0,
                                    accentColor: NeonTheme.neonYellow,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.inventory_2_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                        SizedBox(height: 20.h),
                                        Text(
                                          'No stock',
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
                              ),
                            )
                          : SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  return Padding(
                                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                    child: _buildStockCard(_items[index]),
                                  );
                                },
                                childCount: _items.length,
                              ),
                            ),
                  ],
                ),
              ),
            ),
    );
  }


  Widget _buildTab(String tab, String label) {
    final isSelected = _activeTab == tab;
    return GestureDetector(
      onTap: () => setState(() => _activeTab = tab),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: isSelected
              ? NeonTheme.neonOrange.withOpacity(0.2)
              : NeonTheme.bgCard,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? NeonTheme.neonOrange : NeonTheme.bgCardLight,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? NeonTheme.neonOrange : Colors.white,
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
    final stock = item['stock_quantity'] ?? item['stock'] ?? '0';
    return PremiumListCard(
      title: item['item_name'] ?? 'Unknown',
      subtitle: '${item['item_type'] ?? 'N/A'} • ₹${item['price'] ?? '0'}',
      trailing: 'Stock: $stock',
      leadingIcon: Icons.shopping_bag_rounded,
      accentColor: NeonTheme.neonOrange,
      padding: EdgeInsets.all(20.w),
    );
  }

  Widget _buildSaleCard(Map<String, dynamic> sale) {
    final amount = _getNumericValue(sale['total_amount'] ?? sale['amount']);
    final dateStr = sale['sale_date'] != null
        ? DateFormat('dd MMM yyyy').format(DateTime.tryParse(sale['sale_date'].toString()) ?? DateTime.now())
        : 'N/A';
    return PremiumListCard(
      title: sale['item_name'] ?? 'Unknown',
      subtitle: 'Qty: ${sale['quantity'] ?? '0'} • $dateStr',
      trailing: '₹${amount.toStringAsFixed(2)}',
      leadingIcon: Icons.receipt_long_rounded,
      accentColor: NeonTheme.neonGreen,
      padding: EdgeInsets.all(20.w),
    );
  }

  Widget _buildStockCard(Map<String, dynamic> item) {
    final stock = (_getNumericValue(item['stock_quantity'] ?? item['stock'])).toInt();
    final isLowStock = stock < 10;
    final stockColor = isLowStock ? NeonTheme.warning : NeonTheme.neonOrange;
    final stockLabel = isLowStock ? 'LOW STOCK' : '$stock';

    return PremiumListCard(
      title: item['item_name'] ?? 'Unknown',
      subtitle: '${item['item_type'] ?? 'N/A'} • Stock: $stock',
      trailing: stockLabel,
      leadingIcon: Icons.inventory_2_rounded,
      accentColor: stockColor,
      padding: EdgeInsets.all(20.w),
    );
  }
}
