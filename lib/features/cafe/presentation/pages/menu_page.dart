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
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showMenuItemDialog(),
        backgroundColor: NeonTheme.neonGreen,
        icon: Icon(Icons.add_rounded, color: Colors.black),
        label: Text(
          'Add Item',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? Center(
                child: CircularProgressIndicator(color: NeonTheme.neonGreen),
              )
            : RefreshIndicator(
                onRefresh: _fetchMenu,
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
                                color: NeonTheme.neonGreen.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.restaurant_rounded,
                                color: NeonTheme.neonGreen,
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
                                    'MENU',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage menu items',
                                    style: NeonTheme.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.refresh_rounded, color: NeonTheme.neonGreen),
                              onPressed: _fetchMenu,
                            ),
                          ],
                        ),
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
                            controller: TextEditingController(text: _searchQuery),
                            style: NeonTheme.bodyMedium,
                            decoration: InputDecoration(
                              hintText: 'Search menu items...',
                              hintStyle: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                              prefixIcon: Icon(Icons.search, color: NeonTheme.neonGreen, size: 22.sp),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                            ),
                            onChanged: _onSearchChanged,
                          ),
                        ),
                      ),
                    ),
                    // Filter Section
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 16.w),
                                decoration: BoxDecoration(
                                  color: NeonTheme.bgCard,
                                  borderRadius: BorderRadius.circular(12.r),
                                  border: Border.all(color: NeonTheme.bgCardLight),
                                ),
                                child: DropdownButton<String>(
                                  value: _categoryFilter,
                                  isExpanded: true,
                                  underline: const SizedBox(),
                                  icon: Icon(Icons.filter_list_rounded, color: NeonTheme.neonGreen),
                                  dropdownColor: NeonTheme.bgCard,
                                  style: NeonTheme.bodyMedium,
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
                            SizedBox(width: 12.w),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                              decoration: BoxDecoration(
                                color: NeonTheme.neonBlue.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(color: NeonTheme.neonBlue.withOpacity(0.3)),
                              ),
                              child: Text(
                                '${_filteredItems.length} items',
                                style: TextStyle(
                                  color: NeonTheme.neonBlue,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Menu Items Grid
                    _filteredItems.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: Container(
                                padding: EdgeInsets.all(40.w),
                                child: PremiumCard(
                                  padding: EdgeInsets.all(40.w),
                                  borderRadius: 20.0,
                                  accentColor: NeonTheme.neonGreen,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.restaurant_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        'No menu items found',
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
                                childAspectRatio: 0.7,
                                crossAxisSpacing: 12.w,
                                mainAxisSpacing: 12.h,
                              ),
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  return _buildMenuItemCard(_filteredItems[index]);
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

  Widget _buildMenuItemCard(Map<String, dynamic> item) {
    final name = item['name'] ?? 'Unknown';
    final price = item['price'] ?? 0.0;
    final priceValue = price is int ? price.toDouble() : (price is double ? price : 0.0);
    final category = item['category'] ?? '';
    final isAvailable = item['is_available'] ?? item['available'] ?? true;
    final accentColor = isAvailable ? NeonTheme.neonGreen : NeonTheme.textSecondary;
    final description = item['description']?.toString() ?? '';
    
    // Handle images array (fallback to image_url)
    final List<dynamic> images = (item['images'] is List && (item['images'] as List).isNotEmpty)
        ? item['images'] as List
        : (item['image_url'] != null ? [item['image_url']] : []);
    final bool hasImages = images.isNotEmpty;
    final String? displayImageUrl = hasImages ? images[0].toString() : null;

    return PremiumCard(
      padding: EdgeInsets.zero,
      borderRadius: 20.0,
      accentColor: accentColor,
      enableGlow: true,
      onTap: () => _showMenuItemDialog(menuItem: item),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image Section
          Container(
            height: 150.h,
            width: double.infinity,
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.1),
              borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
            ),
            child: displayImageUrl != null
                ? Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
                        child: Image.network(
                          displayImageUrl,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                          errorBuilder: (context, error, stackTrace) => Container(
                            color: accentColor.withOpacity(0.1),
                            child: Center(
                              child: Icon(
                                Icons.restaurant_menu_rounded,
                                size: 60.sp,
                                color: accentColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (images.length > 1)
                        Positioned(
                          top: 8.h,
                          right: 8.w,
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Text(
                              '+${images.length - 1} more',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                    ],
                  )
                : Center(
                    child: Icon(
                      Icons.restaurant_menu_rounded,
                      size: 60.sp,
                      color: accentColor,
                    ),
                  ),
          ),
          // Content Section
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(12.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 15.sp,
                                color: Colors.white,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              category.toUpperCase(),
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: NeonTheme.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: isAvailable
                              ? NeonTheme.neonGreen.withOpacity(0.2)
                              : NeonTheme.neonRed.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8.r),
                          border: Border.all(
                            color: isAvailable
                                ? NeonTheme.neonGreen.withOpacity(0.4)
                                : NeonTheme.neonRed.withOpacity(0.4),
                          ),
                        ),
                        child: Text(
                          isAvailable ? 'Available' : 'Unavailable',
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w700,
                            color: isAvailable ? NeonTheme.neonGreen : NeonTheme.neonRed,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  if (description.isNotEmpty) ...[
                    SizedBox(height: 8.h),
                    Expanded(
                      child: Text(
                        description,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: NeonTheme.textSecondary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ] else
                    Spacer(),
                  SizedBox(height: 8.h),
                  // Price and Actions
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '₹${priceValue.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w900,
                          color: NeonTheme.neonGreen,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            onTap: () => _showMenuItemDialog(menuItem: item),
                            child: Container(
                              padding: EdgeInsets.all(6.w),
                              decoration: BoxDecoration(
                                color: NeonTheme.neonBlue.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Icon(Icons.edit_rounded, size: 16.sp, color: NeonTheme.neonBlue),
                            ),
                          ),
                          SizedBox(width: 6.w),
                          GestureDetector(
                            onTap: () => _deleteMenuItem(item),
                            child: Container(
                              padding: EdgeInsets.all(6.w),
                              decoration: BoxDecoration(
                                color: NeonTheme.neonRed.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Icon(Icons.delete_rounded, size: 16.sp, color: NeonTheme.neonRed),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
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
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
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
