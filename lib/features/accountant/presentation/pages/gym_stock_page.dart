import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class GymStockPage extends StatefulWidget {
  const GymStockPage({super.key});

  @override
  State<GymStockPage> createState() => _GymStockPageState();
}

class _GymStockPageState extends State<GymStockPage> {
  List<Map<String, dynamic>> _stockItems = [];
  List<Map<String, dynamic>> _filteredItems = [];
  bool _loading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchStock();
  }

  Future<void> _fetchStock() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching gym stock...');
      final response = await api.accountantApi.getGymStock();
      print('✅ Gym stock response: ${response.runtimeType}');
      
      List<Map<String, dynamic>> itemsList = [];
      if (response is List) {
        itemsList = List<Map<String, dynamic>>.from(response.map((e) => e as Map<String, dynamic>));
      } else if (response is Map) {
        final data = (response as Map)['data'];
        if (data is List) {
          itemsList = List<Map<String, dynamic>>.from(data.map((e) => e as Map<String, dynamic>));
        }
      }
      
      print('✅ Parsed ${itemsList.length} stock items');
      setState(() {
        _stockItems = itemsList;
        _filteredItems = itemsList;
        _loading = false;
      });
    } catch (e) {
      print('❌ Error fetching gym stock: $e');
      Get.snackbar('Error', 'Failed to fetch stock: ${e.toString()}');
      setState(() => _loading = false);
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredItems = _stockItems;
      } else {
        _filteredItems = _stockItems.where((item) {
          final name = (item['name'] ?? item['item_name'] ?? '').toString().toLowerCase();
          final searchLower = query.toLowerCase();
          return name.contains(searchLower);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text('Gym Stock', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: _fetchStock,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showStockDialog(),
        backgroundColor: NeonTheme.neonGreen,
        child: Icon(Icons.add_rounded, color: Colors.black, size: 28.sp),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(NeonTheme.spacingLG),
                  child: TextField(
                    onChanged: _onSearchChanged,
                    style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                    decoration: InputDecoration(
                      hintText: 'Search stock...',
                      hintStyle: TextStyle(color: NeonTheme.textSecondary.withOpacity(0.6)),
                      prefixIcon: Icon(Icons.search_rounded, color: NeonTheme.neonBlue, size: 22.sp),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.95),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide.none),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide(color: NeonTheme.neonGreen, width: 2)),
                      contentPadding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingXL, vertical: NeonTheme.spacingLG),
                    ),
                  ),
                ),
                Expanded(
                  child: _filteredItems.isEmpty
                      ? Center(
                          child: Container(
                            padding: EdgeInsets.all(NeonTheme.spacing4XL),
                            decoration: BoxDecoration(
                              color: NeonTheme.bgCard,
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.inventory_2_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                                SizedBox(height: NeonTheme.spacingLG),
                                Text(
                                  'No stock items found',
                                  style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600, color: NeonTheme.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchStock,
                          color: NeonTheme.neonGreen,
                          child: ListView.builder(
                            itemCount: _filteredItems.length,
                            padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG),
                            itemBuilder: (context, index) {
                              return _buildStockCard(_filteredItems[index]);
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildStockCard(Map<String, dynamic> item) {
    final name = item['name'] ?? item['item_name'] ?? 'Unknown';
    final quantity = item['quantity'] ?? item['qty'] ?? 0;
    final unit = item['unit'] ?? item['unit_type'] ?? 'N/A';
    final location = item['location_name'] ?? item['location'];
    
    String subtitle = 'Quantity: $quantity $unit';
    if (location != null) {
      subtitle += ' • Location: $location';
    }
    
    return Padding(
      padding: EdgeInsets.only(bottom: NeonTheme.spacingMD),
      child: PremiumListCard(
        title: name.toString(),
        subtitle: subtitle,
        trailing: '$quantity $unit',
        leadingIcon: Icons.inventory_2_rounded,
        accentColor: NeonTheme.neonOrange,
        onTap: () => _showStockDialog(stockItem: item),
        padding: EdgeInsets.all(NeonTheme.spacingLG),
        customTrailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$quantity $unit',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                color: NeonTheme.neonOrange,
              ),
            ),
            SizedBox(width: NeonTheme.spacingSM),
            GestureDetector(
              onTap: () => _deleteStockItem(item),
              child: Container(
                padding: EdgeInsets.all(NeonTheme.spacingSM),
                decoration: BoxDecoration(
                  color: NeonTheme.neonRed.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(Icons.delete_rounded, color: NeonTheme.neonRed, size: 18.sp),
              ),
            ),
          ],
        ),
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
          'Are you sure you want to delete ${item['name'] ?? item['item_name'] ?? 'this item'}? This action cannot be undone.',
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
        await api.accountantApi.deleteGymStock(item['id']?.toString() ?? item['_id']?.toString() ?? '');
        Get.snackbar('Success', 'Stock item deleted successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
        _fetchStock();
      } catch (e) {
        Get.snackbar('Error', 'Failed to delete stock item: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
      }
    }
  }

  void _showStockDialog({Map<String, dynamic>? stockItem}) {
    final nameController = TextEditingController(text: stockItem?['name'] ?? stockItem?['item_name'] ?? '');
    final quantityController = TextEditingController(text: stockItem?['quantity']?.toString() ?? stockItem?['qty']?.toString() ?? '');
    final unitController = TextEditingController(text: stockItem?['unit'] ?? stockItem?['unit_type'] ?? 'pieces');
    final locationController = TextEditingController(text: stockItem?['location'] ?? stockItem?['location_name'] ?? '');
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
                
                // Name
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
                SizedBox(height: 16.h),
                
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
                    SizedBox(width: 12.w),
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
                SizedBox(height: 16.h),
                
                // Location
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: TextField(
                    controller: locationController,
                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                    decoration: InputDecoration(
                      labelText: 'Location',
                      labelStyle: TextStyle(color: Colors.black54),
                      prefixIcon: Icon(Icons.location_on_rounded, color: Colors.black54),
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
                    SizedBox(width: 12.w),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: isSaving ? null : () async {
                          if (nameController.text.trim().isEmpty || quantityController.text.trim().isEmpty || unitController.text.trim().isEmpty) {
                            Get.snackbar('Error', 'Name, quantity, and unit are required', backgroundColor: NeonTheme.error, colorText: Colors.white);
                            return;
                          }
                          
                          setState(() => isSaving = true);
                          try {
                            final data = {
                              'name': nameController.text.trim(),
                              'quantity': int.tryParse(quantityController.text.trim()) ?? 0,
                              'unit': unitController.text.trim(),
                            };
                            if (locationController.text.trim().isNotEmpty) {
                              data['location'] = locationController.text.trim();
                            }
                            
                            if (stockItem == null) {
                              await api.accountantApi.createGymStock(data);
                              Get.snackbar('Success', 'Stock item created successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
                            } else {
                              await api.accountantApi.updateGymStock(stockItem['id'].toString(), data);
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
}
