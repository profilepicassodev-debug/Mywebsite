import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class CafeStockPage extends StatefulWidget {
  const CafeStockPage({super.key});

  @override
  State<CafeStockPage> createState() => _CafeStockPageState();
}

class _CafeStockPageState extends State<CafeStockPage> {
  List<Map<String, dynamic>> _stockItems = [];
  List<Map<String, dynamic>> _filteredItems = [];
  bool _loading = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  
  // Reports state
  bool _showReports = false;
  Map<String, dynamic>? _reportData;
  String _reportPeriod = 'monthly'; // monthly, yearly
  int _reportYear = DateTime.now().year;
  int _reportMonth = DateTime.now().month;

  @override
  void initState() {
    super.initState();
    _fetchStock();
    _searchController.addListener(() {
      _onSearchChanged(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchStock() async {
    setState(() => _loading = true);
    try {
      final response = await api.cafeApi.getStock(params: {});
      List<Map<String, dynamic>> itemsList = [];
      if (response is List) {
        itemsList = (response as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      } else if (response is Map) {
        final data = (response as Map)['data'];
        if (data != null && data is List) {
          itemsList = (data as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }
      setState(() {
        _stockItems = itemsList;
        _filteredItems = itemsList;
      });
    } catch (e) {
      print('❌ Error fetching stock: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to fetch stock. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      if (mounted) {
        setState(() {
          _stockItems = [];
          _filteredItems = [];
        });
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredItems = _stockItems;
      } else {
        _filteredItems = _stockItems.where((item) {
          final name = (item['name'] ?? '').toString().toLowerCase();
          final searchLower = query.toLowerCase();
          return name.contains(searchLower);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showStockDialog(),
        backgroundColor: NeonTheme.neonGreen,
        icon: Icon(Icons.add_rounded, color: Colors.black),
        label: Text(
          'Add Stock',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? Center(
                child: CircularProgressIndicator(color: NeonTheme.neonGreen),
              )
            : RefreshIndicator(
                onRefresh: _fetchStock,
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
                                Icons.inventory_rounded,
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
                                    'STOCK',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage inventory',
                                    style: NeonTheme.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Reports Button
                            IconButton(
                              icon: Icon(Icons.description_rounded, color: NeonTheme.neonBlue, size: 24.sp),
                              onPressed: () {
                                setState(() {
                                  _showReports = !_showReports;
                                  if (!_showReports) {
                                    _reportData = null;
                                  }
                                });
                              },
                              tooltip: 'Stock Reports',
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Reports Section
                    if (_showReports)
                      SliverToBoxAdapter(
                        child: Container(
                          margin: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                          padding: EdgeInsets.all(20.w),
                          decoration: BoxDecoration(
                            color: NeonTheme.bgCard,
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(color: NeonTheme.bgCardLight, width: 2),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Generate Stock Reports',
                                      style: TextStyle(
                                        fontSize: 18.sp,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  if (_reportData != null)
                                    TextButton.icon(
                                      onPressed: _copyReportToClipboard,
                                      icon: Icon(Icons.copy_rounded, size: 16.sp, color: NeonTheme.neonBlue),
                                      label: Text(
                                        'Copy',
                                        style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700, color: NeonTheme.neonBlue),
                                      ),
                                    ),
                                ],
                              ),
                              SizedBox(height: 20.h),
                              // Period Selection
                              Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12.r),
                                      ),
                                      child: DropdownButton<String>(
                                        value: _reportPeriod,
                                        isExpanded: true,
                                        underline: SizedBox(),
                                        style: TextStyle(color: Colors.black, fontSize: 14.sp),
                                        items: [
                                          DropdownMenuItem(value: 'monthly', child: Text('Monthly')),
                                          DropdownMenuItem(value: 'yearly', child: Text('Yearly')),
                                        ],
                                        onChanged: (value) {
                                          setState(() => _reportPeriod = value ?? 'monthly');
                                        },
                                      ),
                                    ),
                                  ),
                                  if (_reportPeriod == 'monthly') ...[
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Container(
                                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(12.r),
                                        ),
                                        child: DropdownButton<int>(
                                          value: _reportMonth,
                                          isExpanded: true,
                                          underline: SizedBox(),
                                          style: TextStyle(color: Colors.black, fontSize: 14.sp),
                                          items: List.generate(12, (index) {
                                            final month = index + 1;
                                            return DropdownMenuItem(
                                              value: month,
                                              child: Text(DateFormat('MMMM').format(DateTime(2024, month))),
                                            );
                                          }),
                                          onChanged: (value) {
                                            setState(() => _reportMonth = value ?? DateTime.now().month);
                                          },
                                        ),
                                      ),
                                    ),
                                  ],
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Container(
                                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12.r),
                                      ),
                                      child: DropdownButton<int>(
                                        value: _reportYear,
                                        isExpanded: true,
                                        underline: SizedBox(),
                                        style: TextStyle(color: Colors.black, fontSize: 14.sp),
                                        items: List.generate(11, (index) {
                                          final year = DateTime.now().year - 5 + index;
                                          return DropdownMenuItem(value: year, child: Text('$year'));
                                        }),
                                        onChanged: (value) {
                                          setState(() => _reportYear = value ?? DateTime.now().year);
                                        },
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  ElevatedButton.icon(
                                    onPressed: _generateReport,
                                    icon: Icon(Icons.calendar_today_rounded, size: 18.sp),
                                    label: Text('Generate', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: NeonTheme.neonBlue,
                                      foregroundColor: Colors.white,
                                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                                    ),
                                  ),
                                ],
                              ),
                              // Report Display
                              if (_reportData != null) ...[
                                SizedBox(height: 24.h),
                                Container(
                                  padding: EdgeInsets.all(16.w),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12.r),
                                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Report: ${_reportData!['date_label'] ?? 'N/A'}',
                                        style: TextStyle(
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(height: 16.h),
                                      // Summary Stats
                                      Row(
                                        children: [
                                          Expanded(
                                            child: _buildReportStatCard(
                                              'Total Items',
                                              '${_reportData!['summary']?['total_items'] ?? 0}',
                                              NeonTheme.neonBlue,
                                            ),
                                          ),
                                          SizedBox(width: 8.w),
                                          Expanded(
                                            child: _buildReportStatCard(
                                              'Low Stock',
                                              '${_reportData!['summary']?['low_stock_items'] ?? 0}',
                                              NeonTheme.error,
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 8.h),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: _buildReportStatCard(
                                              'Checkouts',
                                              '${_reportData!['summary']?['total_checkouts'] ?? 0}',
                                              NeonTheme.neonGreen,
                                            ),
                                          ),
                                          SizedBox(width: 8.w),
                                          Expanded(
                                            child: _buildReportStatCard(
                                              'Qty Checked Out',
                                              '${_reportData!['summary']?['total_quantity_checked_out'] ?? 0}',
                                              NeonTheme.neonYellow,
                                            ),
                                          ),
                                        ],
                                      ),
                                      // Report Items List
                                      if (_reportData!['items'] != null && (_reportData!['items'] as List).isNotEmpty) ...[
                                        SizedBox(height: 20.h),
                                        Text(
                                          'Items Detail',
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                        SizedBox(height: 12.h),
                                        ...((_reportData!['items'] as List).take(10).map((item) {
                                          final itemMap = item as Map<String, dynamic>;
                                          final isLowStock = itemMap['is_low_stock'] == true;
                                          return Container(
                                            margin: EdgeInsets.only(bottom: 8.h),
                                            padding: EdgeInsets.all(12.w),
                                            decoration: BoxDecoration(
                                              color: isLowStock
                                                  ? NeonTheme.error.withOpacity(0.1)
                                                  : Colors.white.withOpacity(0.05),
                                              borderRadius: BorderRadius.circular(10.r),
                                              border: Border.all(
                                                color: isLowStock
                                                    ? NeonTheme.error.withOpacity(0.3)
                                                    : Colors.white.withOpacity(0.1),
                                              ),
                                            ),
                                            child: Row(
                                              children: [
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        itemMap['item_name'] ?? 'N/A',
                                                        style: TextStyle(
                                                          fontSize: 13.sp,
                                                          fontWeight: FontWeight.w700,
                                                          color: Colors.white,
                                                        ),
                                                      ),
                                                      SizedBox(height: 4.h),
                                                      Text(
                                                        '${itemMap['current_quantity'] ?? 0} ${itemMap['unit'] ?? ''} / Min: ${itemMap['min_quantity'] ?? 0} ${itemMap['unit'] ?? ''}',
                                                        style: TextStyle(
                                                          fontSize: 11.sp,
                                                          color: NeonTheme.textSecondary,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Container(
                                                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                                                  decoration: BoxDecoration(
                                                    color: isLowStock
                                                        ? NeonTheme.error.withOpacity(0.2)
                                                        : NeonTheme.neonGreen.withOpacity(0.2),
                                                    borderRadius: BorderRadius.circular(6.r),
                                                  ),
                                                  child: Text(
                                                    isLowStock ? 'Low' : 'OK',
                                                    style: TextStyle(
                                                      fontSize: 11.sp,
                                                      fontWeight: FontWeight.w700,
                                                      color: isLowStock ? NeonTheme.error : NeonTheme.neonGreen,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }).toList()),
                                        if ((_reportData!['items'] as List).length > 10)
                                          Padding(
                                            padding: EdgeInsets.only(top: 8.h),
                                            child: Text(
                                              '+ ${(_reportData!['items'] as List).length - 10} more items',
                                              style: TextStyle(
                                                fontSize: 12.sp,
                                                color: NeonTheme.textTertiary,
                                                fontStyle: FontStyle.italic,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    // Low Stock Alert Banner
                    SliverToBoxAdapter(
                      child: Builder(
                        builder: (context) {
                          final lowStockItems = _stockItems.where((item) {
                            final quantity = item['quantity'] ?? 0;
                            final quantityValue = quantity is int ? quantity : (quantity is double ? quantity.toDouble() : 0.0);
                            final reorderLevel = item['reorder_level'] ?? item['min_quantity'] ?? 10;
                            final reorderLevelValue = reorderLevel is int ? reorderLevel : (reorderLevel is double ? reorderLevel.toDouble() : 10.0);
                            return quantityValue <= reorderLevelValue;
                          }).toList();
                          
                          if (lowStockItems.isEmpty) return SizedBox.shrink();
                          
                          return Container(
                            margin: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
                            padding: EdgeInsets.all(16.w),
                            decoration: BoxDecoration(
                              color: NeonTheme.warning.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(color: NeonTheme.warning.withOpacity(0.5), width: 2),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(8.w),
                                  decoration: BoxDecoration(
                                    color: NeonTheme.warning.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(10.r),
                                    border: Border.all(color: NeonTheme.warning.withOpacity(0.5)),
                                  ),
                                  child: Icon(Icons.warning_rounded, color: NeonTheme.warning, size: 24.sp),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Text(
                                    '${lowStockItems.length} item(s) need reordering',
                                    style: TextStyle(
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    // Search Section
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          decoration: BoxDecoration(
                            color: NeonTheme.bgCard,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: NeonTheme.bgCardLight),
                          ),
                          child: TextField(
                            controller: _searchController,
                            style: NeonTheme.bodyMedium,
                            decoration: InputDecoration(
                              hintText: 'Search stock...',
                              hintStyle: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                              prefixIcon: Icon(Icons.search, color: NeonTheme.neonBlue, size: 22.sp),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Stock Items Grid
                    _filteredItems.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: Container(
                                padding: EdgeInsets.all(40.w),
                                child: PremiumCard(
                                  padding: EdgeInsets.all(40.w),
                                  borderRadius: 20.0,
                                  accentColor: NeonTheme.neonBlue,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.inventory_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        'No stock items found',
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
                        : SliverPadding(
                            padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                            sliver: SliverGrid(
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 0.75,
                                crossAxisSpacing: 12.w,
                                mainAxisSpacing: 12.h,
                              ),
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  return _buildStockCard(_filteredItems[index]);
                                },
                                childCount: _filteredItems.length,
                              ),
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

  Widget _buildStockCard(Map<String, dynamic> item) {
    final itemName = item['item_name'] ?? item['name'] ?? 'Unknown';
    final quantity = item['quantity'] ?? 0;
    final quantityValue = quantity is int ? quantity : (quantity is double ? quantity.toDouble() : 0.0);
    final reorderLevel = item['reorder_level'] ?? item['min_quantity'] ?? 10;
    final reorderLevelValue = reorderLevel is int ? reorderLevel : (reorderLevel is double ? reorderLevel.toDouble() : 10.0);
    final unit = item['unit'] ?? 'N/A';
    final category = item['category'] ?? '';
    final lowStock = quantityValue <= reorderLevelValue;
    final accentColor = lowStock ? NeonTheme.warning : NeonTheme.neonBlue;

    return PremiumCard(
      padding: EdgeInsets.all(16.w),
      borderRadius: 20.0,
      accentColor: accentColor,
      enableGlow: lowStock,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      itemName,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (category.isNotEmpty) ...[
                      SizedBox(height: 4.h),
                      Text(
                        category,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: NeonTheme.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: lowStock
                      ? NeonTheme.warning.withOpacity(0.3)
                      : NeonTheme.neonGreen.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                    color: lowStock
                        ? NeonTheme.warning.withOpacity(0.5)
                        : NeonTheme.neonGreen.withOpacity(0.5),
                  ),
                ),
                child: Text(
                  lowStock ? 'LOW' : 'OK',
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                    color: lowStock ? NeonTheme.warning : NeonTheme.neonGreen,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          // Quantity and Reorder Level
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Quantity',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: NeonTheme.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '$quantityValue $unit',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Reorder Level',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: NeonTheme.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '$reorderLevelValue $unit',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (lowStock) ...[
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: NeonTheme.warning.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: NeonTheme.warning.withOpacity(0.4)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.warning_rounded, size: 16.sp, color: NeonTheme.warning),
                  SizedBox(width: 6.w),
                  Text(
                    'Reorder needed',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      color: NeonTheme.warning,
                    ),
                  ),
                ],
              ),
            ),
          ],
          SizedBox(height: 12.h),
          // Actions
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showStockDialog(stockItem: item),
                  icon: Icon(Icons.edit_rounded, size: 16.sp),
                  label: Text('Edit', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: NeonTheme.neonBlue,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _deleteStockItem(item),
                  icon: Icon(Icons.delete_rounded, size: 16.sp),
                  label: Text('Delete', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: NeonTheme.neonRed,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _deleteStockItem(Map<String, dynamic> item) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: NeonTheme.bgCard,
        title: Text(
          'DELETE STOCK ITEM',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5),
        ),
        content: Text(
          'Are you sure you want to delete ${item['item_name'] ?? item['name'] ?? 'this stock item'}? This action cannot be undone.',
          style: TextStyle(color: NeonTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(
              'CANCEL',
              style: TextStyle(color: NeonTheme.textSecondary, fontWeight: FontWeight.w700),
            ),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: Text(
              'DELETE',
              style: TextStyle(color: NeonTheme.neonRed, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await api.cafeApi.deleteStock(item['id']?.toString() ?? item['_id']?.toString() ?? '');
        Get.snackbar('Success', 'Stock item deleted successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
        _fetchStock();
      } catch (e) {
        Get.snackbar('Error', 'Failed to delete stock item: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
      }
    }
  }

  void _showStockDialog({Map<String, dynamic>? stockItem}) {
    final nameController = TextEditingController(text: stockItem?['item_name'] ?? stockItem?['name'] ?? '');
    final quantityController = TextEditingController(text: stockItem?['quantity']?.toString() ?? '');
    final unitController = TextEditingController(text: stockItem?['unit'] ?? 'pieces');
    final reorderLevelController = TextEditingController(text: stockItem?['reorder_level']?.toString() ?? stockItem?['min_quantity']?.toString() ?? '10');
    final categoryController = TextEditingController(text: stockItem?['category'] ?? '');
    bool isSaving = false;

    Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setState) => Container(
          padding: EdgeInsets.all(NeonTheme.spacing2XL),
          decoration: BoxDecoration(
            color: NeonTheme.bgCard,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        stockItem == null ? 'ADD STOCK ITEM' : 'EDIT STOCK ITEM',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 20.sp,
                          color: Colors.white,
                          letterSpacing: 2.0,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded, color: NeonTheme.textSecondary),
                      onPressed: () => Get.back(),
                    ),
                  ],
                ),
                SizedBox(height: 24.h),
                
                // Item Name
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: TextField(
                    controller: nameController,
                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                    decoration: InputDecoration(
                      labelText: 'Item Name *',
                      labelStyle: TextStyle(color: Colors.black54),
                      prefixIcon: Icon(Icons.label_rounded, color: Colors.black54),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.95),
                    ),
                  ),
                ),
                SizedBox(height: NeonTheme.spacingLG),
                
                // Category
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: TextField(
                    controller: categoryController,
                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                    decoration: InputDecoration(
                      labelText: 'Category',
                      labelStyle: TextStyle(color: Colors.black54),
                      prefixIcon: Icon(Icons.category_rounded, color: Colors.black54),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.95),
                    ),
                  ),
                ),
                SizedBox(height: NeonTheme.spacingLG),
                
                // Quantity and Unit
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: TextField(
                          controller: quantityController,
                          keyboardType: TextInputType.number,
                          style: TextStyle(color: Colors.black, fontSize: 15.sp),
                          decoration: InputDecoration(
                            labelText: 'Quantity *',
                            labelStyle: TextStyle(color: Colors.black54),
                            prefixIcon: Icon(Icons.numbers_rounded, color: Colors.black54),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16.r),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.95),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: NeonTheme.spacingMD),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: TextField(
                          controller: unitController,
                          style: TextStyle(color: Colors.black, fontSize: 15.sp),
                          decoration: InputDecoration(
                            labelText: 'Unit *',
                            labelStyle: TextStyle(color: Colors.black54),
                            prefixIcon: Icon(Icons.scale_rounded, color: Colors.black54),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16.r),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.95),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: NeonTheme.spacingLG),
                
                // Reorder Level
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: TextField(
                    controller: reorderLevelController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                    decoration: InputDecoration(
                      labelText: 'Reorder Level',
                      labelStyle: TextStyle(color: Colors.black54),
                      prefixIcon: Icon(Icons.warning_rounded, color: Colors.black54),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.95),
                    ),
                  ),
                ),
                SizedBox(height: 24.h),
                
                // Buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: isSaving ? null : () => Get.back(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: NeonTheme.bgCardLight,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                        ),
                        child: Text('Cancel', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    SizedBox(width: NeonTheme.spacingMD),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: isSaving ? null : () async {
                          if (nameController.text.trim().isEmpty || quantityController.text.trim().isEmpty || unitController.text.trim().isEmpty) {
                            Get.snackbar('Error', 'Item name, quantity, and unit are required', backgroundColor: NeonTheme.error, colorText: Colors.white);
                            return;
                          }
                          
                          setState(() => isSaving = true);
                          try {
                            final data = {
                              'item_name': nameController.text.trim(),
                              'quantity': int.tryParse(quantityController.text.trim()) ?? 0,
                              'unit': unitController.text.trim(),
                            };
                            if (categoryController.text.trim().isNotEmpty) {
                              data['category'] = categoryController.text.trim();
                            }
                            if (reorderLevelController.text.trim().isNotEmpty) {
                              data['reorder_level'] = int.tryParse(reorderLevelController.text.trim()) ?? 10;
                            }
                            
                            if (stockItem == null) {
                              await api.cafeApi.createStock(data);
                              Get.snackbar('Success', 'Stock item created successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
                            } else {
                              await api.cafeApi.updateStock(stockItem['id'].toString(), data);
                              Get.snackbar('Success', 'Stock item updated successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
                            }
                            Get.back();
                            _fetchStock();
                          } catch (e) {
                            Get.snackbar('Error', 'Failed to save stock item: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
                          } finally {
                            if (mounted) setState(() => isSaving = false);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: NeonTheme.neonGreen,
                          foregroundColor: Colors.black,
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                        ),
                        child: isSaving
                            ? SizedBox(width: 20.w, height: 20.w, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.black)))
                            : Text(stockItem == null ? 'Create' : 'Update', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  Widget _buildReportStatCard(String label, String value, Color color) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              color: NeonTheme.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _generateReport() async {
    try {
      final params = <String, String>{
        'period': _reportPeriod,
        'year': _reportYear.toString(),
      };
      if (_reportPeriod == 'monthly') {
        params['month'] = _reportMonth.toString();
      }

      final response = await api.cafeApi.getStockReports(params: params);
      Map<String, dynamic> reportData = {};
      if (response is Map) {
        reportData = Map<String, dynamic>.from(response);
      } else if (response is Map && (response as Map).containsKey('data')) {
        reportData = Map<String, dynamic>.from((response as Map)['data']);
      }

      setState(() {
        _reportData = reportData;
      });

      Get.snackbar(
        'Success',
        'Report generated successfully',
        snackPosition: SnackPosition.TOP,
        backgroundColor: NeonTheme.neonGreen,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to generate report: ${e.toString()}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: NeonTheme.error,
        colorText: Colors.white,
      );
    }
  }

  Future<void> _copyReportToClipboard() async {
    if (_reportData == null) return;

    try {
      final buffer = StringBuffer();
      buffer.writeln('Stock Inventory Report - ${_reportData!['date_label'] ?? 'N/A'}');
      buffer.writeln('Generated on: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now())}');
      buffer.writeln('');
      buffer.writeln('SUMMARY');
      buffer.writeln('-------');
      buffer.writeln('Total Items: ${_reportData!['summary']?['total_items'] ?? 0}');
      buffer.writeln('Low Stock Items: ${_reportData!['summary']?['low_stock_items'] ?? 0}');
      buffer.writeln('Total Checkouts: ${_reportData!['summary']?['total_checkouts'] ?? 0}');
      buffer.writeln('Total Quantity Checked Out: ${_reportData!['summary']?['total_quantity_checked_out'] ?? 0}');
      buffer.writeln('');
      buffer.writeln('ITEMS DETAIL');
      buffer.writeln('-----------');
      
      if (_reportData!['items'] != null && _reportData!['items'] is List) {
        for (var item in _reportData!['items'] as List) {
          final itemMap = item as Map<String, dynamic>;
          buffer.writeln('');
          buffer.writeln('${itemMap['item_name'] ?? 'N/A'} (${itemMap['category'] ?? 'N/A'})');
          buffer.writeln('  Current Quantity: ${itemMap['current_quantity'] ?? 0} ${itemMap['unit'] ?? ''}');
          buffer.writeln('  Min Quantity: ${itemMap['min_quantity'] ?? 0} ${itemMap['unit'] ?? ''}');
          buffer.writeln('  Quantity Checked Out: ${itemMap['quantity_checked_out'] ?? 0} ${itemMap['unit'] ?? ''}');
          buffer.writeln('  Status: ${itemMap['is_low_stock'] == true ? 'LOW STOCK' : 'IN STOCK'}');
        }
      }

      await Clipboard.setData(ClipboardData(text: buffer.toString()));
      Get.snackbar(
        'Success',
        'Report copied to clipboard',
        snackPosition: SnackPosition.TOP,
        backgroundColor: NeonTheme.neonGreen,
        colorText: Colors.white,
        duration: Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to copy report: ${e.toString()}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: NeonTheme.error,
        colorText: Colors.white,
      );
    }
  }
}
