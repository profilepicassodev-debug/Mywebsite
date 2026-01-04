import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  List<Map<String, dynamic>> _menuItems = [];
  List<Map<String, dynamic>> _filteredItems = [];
  bool _loading = true;
  String _searchQuery = '';
  String _categoryFilter = 'all';

  @override
  void initState() {
    super.initState();
    _fetchMenu();
  }

  Future<void> _fetchMenu() async {
    setState(() => _loading = true);
    try {
      final response = await api.cafeApi.getMenu(params: {});
      List<Map<String, dynamic>> itemsList = [];
      if (response is List) {
        itemsList = List<Map<String, dynamic>>.from(response);
      } else {
        try {
          final mapResponse = response as Map;
          final data = mapResponse['data'];
          if (data != null && data is List) {
            itemsList = List<Map<String, dynamic>>.from((data as List).map((e) => e as Map<String, dynamic>));
          }
        } catch (e) {
          itemsList = [];
        }
      }
      setState(() {
        _menuItems = itemsList;
        _applyFilters();
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch menu: ${e.toString()}');
      print('Error fetching menu: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _applyFilters() {
    setState(() {
      _filteredItems = _menuItems.where((item) {
        // Search filter
        if (_searchQuery.isNotEmpty) {
          final name = (item['name'] ?? '').toString().toLowerCase();
          final description = (item['description'] ?? '').toString().toLowerCase();
          final searchLower = _searchQuery.toLowerCase();
          if (!name.contains(searchLower) && !description.contains(searchLower)) {
            return false;
          }
        }

        // Category filter
        if (_categoryFilter != 'all') {
          final category = (item['category'] ?? '').toString().toLowerCase();
          if (category != _categoryFilter) {
            return false;
          }
        }

        return true;
      }).toList();
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
    _applyFilters();
  }

  void _onCategoryFilterChanged(String? value) {
    setState(() {
      _categoryFilter = value ?? 'all';
    });
    _applyFilters();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text(
          'Menu',
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: NeonTheme.neonGreen),
            onPressed: _fetchMenu,
          ),
          IconButton(
            icon: Icon(Icons.add_rounded, color: NeonTheme.neonGreen),
            onPressed: () => _showMenuItemDialog(),
          ),
        ],
      ),
      body: _loading
          ? Center(
              child: CircularProgressIndicator(color: NeonTheme.neonGreen),
            )
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(100.r),
                        ),
                        child: TextField(
                          controller: TextEditingController(text: _searchQuery),
                          style: TextStyle(color: Colors.black, fontSize: 15.sp, fontWeight: FontWeight.w500),
                          decoration: InputDecoration(
                            hintText: 'Search menu items...',
                            hintStyle: TextStyle(color: Colors.black54, fontSize: 15.sp),
                            prefixIcon: Icon(Icons.search_rounded, color: Colors.black, size: 22.sp),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG, vertical: NeonTheme.spacingMD),
                          ),
                          onChanged: _onSearchChanged,
                        ),
                      ),
                      SizedBox(height: NeonTheme.spacingMD),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingMD, vertical: NeonTheme.spacingSM),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(100.r),
                              ),
                              child: DropdownButton<String>(
                                value: _categoryFilter,
                                isExpanded: true,
                                underline: const SizedBox(),
                                icon: Icon(Icons.filter_list_rounded, color: Colors.black),
                                style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                dropdownColor: Colors.white,
                                items: const [
                                  DropdownMenuItem(value: 'all', child: Text('All Categories')),
                                  DropdownMenuItem(value: 'food', child: Text('Food')),
                                  DropdownMenuItem(value: 'beverage', child: Text('Beverage')),
                                  DropdownMenuItem(value: 'supplement', child: Text('Supplement')),
                                ],
                                onChanged: _onCategoryFilterChanged,
                              ),
                            ),
                          ),
                          SizedBox(width: NeonTheme.spacingMD),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                            decoration: NeonTheme.pillButton(color: NeonTheme.neonBlue, isActive: true),
                            child: Text(
                              '${_filteredItems.length} items',
                              style: TextStyle(color: Colors.white, fontSize: 12.sp, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _filteredItems.isEmpty
                      ? Center(
                          child: Container(
                            padding: EdgeInsets.all(NeonTheme.spacing4XL),
                            decoration: NeonTheme.modernCard(),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.restaurant_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                                SizedBox(height: NeonTheme.spacingLG),
                                Text(
                                  'No menu items found',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    color: NeonTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchMenu,
                          color: NeonTheme.neonGreen,
                          backgroundColor: NeonTheme.bgCard,
                          child: ListView.builder(
                            itemCount: _filteredItems.length,
                            padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG),
                            itemBuilder: (context, index) {
                              return _buildMenuItemCard(_filteredItems[index]);
                            },
                          ),
                        ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItemCard(Map<String, dynamic> item) {
    final name = item['name'] ?? 'Unknown';
    final price = item['price'] ?? 0.0;
    final priceValue = price is int ? price.toDouble() : (price is double ? price : 0.0);
    final category = item['category'] ?? '';
    final isAvailable = item['is_available'] ?? item['available'] ?? true;
    final accentColor = isAvailable ? NeonTheme.neonGreen : NeonTheme.textSecondary;
    final description = item['description']?.toString() ?? '';
    final stock = item['stock']?.toString();

    String subtitle = '';
    if (category.isNotEmpty) {
      subtitle = category.toUpperCase();
    }
    if (description.isNotEmpty) {
      subtitle = subtitle.isEmpty ? description : '$subtitle • $description';
    }

    return Padding(
      padding: EdgeInsets.only(bottom: NeonTheme.spacingMD),
      child: PremiumListCard(
        title: name,
        subtitle: subtitle,
        leadingIcon: Icons.restaurant_rounded,
        accentColor: accentColor,
        onTap: () => _showMenuItemDialog(menuItem: item),
        padding: EdgeInsets.all(NeonTheme.spacingLG),
        customTrailing: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '₹${priceValue.toStringAsFixed(0)}',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 18.sp,
                color: accentColor,
              ),
            ),
            if (stock != null) ...[
              SizedBox(height: NeonTheme.spacingXS),
              Text(
                'Stock: $stock',
                style: TextStyle(
                  color: NeonTheme.textSecondary,
                  fontSize: 10.sp,
                ),
              ),
            ],
            if (!isAvailable) ...[
              SizedBox(height: NeonTheme.spacingXS),
              Text(
                'UNAVAILABLE',
                style: TextStyle(
                  fontSize: 9.sp,
                  fontWeight: FontWeight.bold,
                  color: NeonTheme.neonRed,
                ),
              ),
            ],
            SizedBox(width: NeonTheme.spacingSM),
            GestureDetector(
              onTap: () => _deleteMenuItem(item),
              child: Container(
                padding: EdgeInsets.all(NeonTheme.spacingSM),
                margin: EdgeInsets.only(left: NeonTheme.spacingSM),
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

  Future<void> _deleteMenuItem(Map<String, dynamic> item) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: NeonTheme.bgCard,
        title: Text(
          'DELETE MENU ITEM',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5),
        ),
        content: Text(
          'Are you sure you want to delete ${item['name'] ?? 'this menu item'}? This action cannot be undone.',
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
        await api.cafeApi.deleteMenuItem(item['id'] ?? item['_id']);
        Get.snackbar('Success', 'Menu item deleted successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
        _fetchMenu();
      } catch (e) {
        Get.snackbar('Error', 'Failed to delete menu item: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
      }
    }
  }

  void _showMenuItemDialog({Map<String, dynamic>? menuItem}) {
    final nameController = TextEditingController(text: menuItem?['name'] ?? '');
    final priceController = TextEditingController(text: menuItem?['price']?.toString() ?? '');
    final descriptionController = TextEditingController(text: menuItem?['description'] ?? '');
    String selectedCategory = menuItem?['category'] ?? 'beverage';
    bool isAvailable = menuItem?['is_available'] ?? menuItem?['available'] ?? true;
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
                        menuItem == null ? 'ADD MENU ITEM' : 'EDIT MENU ITEM',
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
                SizedBox(height: NeonTheme.spacing2XL),
                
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
                      prefixIcon: Icon(Icons.restaurant_rounded, color: Colors.black54),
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
                
                // Category
                Container(
                  padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: DropdownButtonFormField<String>(
                    value: selectedCategory,
                    decoration: InputDecoration(
                      labelText: 'Category *',
                      labelStyle: TextStyle(color: Colors.black54),
                      prefixIcon: Icon(Icons.category_rounded, color: Colors.black54),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    dropdownColor: Colors.white,
                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                    items: ['beverage', 'food', 'snack', 'supplement'].map((cat) {
                      return DropdownMenuItem(
                        value: cat,
                        child: Text(cat[0].toUpperCase() + cat.substring(1)),
                      );
                    }).toList(),
                    onChanged: (value) => setState(() => selectedCategory = value ?? 'beverage'),
                  ),
                ),
                SizedBox(height: 16.h),
                
                // Price
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: TextField(
                    controller: priceController,
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                    decoration: InputDecoration(
                      labelText: 'Price (₹) *',
                      labelStyle: TextStyle(color: Colors.black54),
                      prefixIcon: Icon(Icons.currency_rupee_rounded, color: Colors.black54),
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
                
                // Description
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: TextField(
                    controller: descriptionController,
                    maxLines: 3,
                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                    decoration: InputDecoration(
                      labelText: 'Description',
                      labelStyle: TextStyle(color: Colors.black54),
                      prefixIcon: Icon(Icons.description_rounded, color: Colors.black54),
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
                
                // Available Status
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: NeonTheme.bgCardLight,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Row(
                    children: [
                      Checkbox(
                        value: isAvailable,
                        onChanged: (val) => setState(() => isAvailable = val ?? true),
                        activeColor: NeonTheme.neonGreen,
                      ),
                      Text('Available', style: TextStyle(fontSize: 14.sp, color: Colors.white)),
                    ],
                  ),
                ),
                SizedBox(height: NeonTheme.spacing2XL),
                
                // Buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: isSaving ? null : () => Get.back(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: NeonTheme.bgCardLight,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: NeonTheme.spacingMD),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                        ),
                        child: Text('Cancel', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    SizedBox(width: NeonTheme.spacingMD),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: isSaving ? null : () async {
                          if (nameController.text.trim().isEmpty || priceController.text.trim().isEmpty) {
                            Get.snackbar('Error', 'Name and price are required', backgroundColor: NeonTheme.error, colorText: Colors.white);
                            return;
                          }
                          
                          setState(() => isSaving = true);
                          try {
                            final data = {
                              'name': nameController.text.trim(),
                              'category': selectedCategory,
                              'price': double.tryParse(priceController.text.trim()) ?? 0.0,
                              'description': descriptionController.text.trim(),
                              'visible': isAvailable,
                            };
                            
                            if (menuItem == null) {
                              await api.cafeApi.createMenuItem(data);
                              Get.snackbar('Success', 'Menu item added successfully', backgroundColor: NeonTheme.neonGreen, colorText: Colors.black);
                            } else {
                              await api.cafeApi.updateMenuItem(menuItem['id'] ?? menuItem['_id'], data);
                              Get.snackbar('Success', 'Menu item updated successfully', backgroundColor: NeonTheme.neonGreen, colorText: Colors.black);
                            }
                            Get.back();
                            _fetchMenu();
                          } catch (e) {
                            Get.snackbar('Error', 'Failed to save menu item: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
                            if (mounted) setState(() => isSaving = false);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: NeonTheme.neonGreen,
                          foregroundColor: Colors.black,
                          padding: EdgeInsets.symmetric(vertical: NeonTheme.spacingMD),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                        ),
                        child: isSaving
                            ? SizedBox(width: 20.w, height: 20.w, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.black)))
                            : Text(menuItem == null ? 'Add' : 'Update', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: NeonTheme.spacingXL),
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
