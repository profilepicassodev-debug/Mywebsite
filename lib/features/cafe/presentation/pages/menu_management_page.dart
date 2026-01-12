import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class MenuManagementPage extends StatefulWidget {
  const MenuManagementPage({Key? key}) : super(key: key);

  @override
  State<MenuManagementPage> createState() => _MenuManagementPageState();
}

class _MenuManagementPageState extends State<MenuManagementPage> {
  List<Map<String, dynamic>> menuItems = [];
  bool isLoading = false;
  String selectedCategory = 'all';

  @override
  void initState() {
    super.initState();
    fetchMenu();
  }

  Future<void> fetchMenu() async {
    setState(() => isLoading = true);
    try {
      final response = await api.cafeApi.getMenu(params: {});
      List<Map<String, dynamic>> itemsList = [];
      if (response is List) {
        itemsList = (response as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      } else if (response is Map) {
        final data = response['data'];
        if (data is List) {
          itemsList = (data as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }
      setState(() {
        menuItems = itemsList;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch menu: ${e.toString()}');
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> deleteItem(String id) async {
    try {
      await api.cafeApi.deleteMenuItem(id);
      Get.snackbar('Success', 'Item deleted successfully', backgroundColor: NeonTheme.bgCard, colorText: Colors.white);
      fetchMenu();
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete item: ${e.toString()}');
    }
  }

  void showAddItemDialog({Map<String, dynamic>? item}) {
    final nameController = TextEditingController(text: item?['name'] ?? '');
    final priceController = TextEditingController(text: item?['price']?.toString() ?? '');
    final descriptionController = TextEditingController(text: item?['description'] ?? '');
    String category = item?['category'] ?? 'beverage';
    bool available = item?['is_available'] ?? item?['available'] ?? true;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: NeonTheme.bgCard,
          title: Text(item == null ? 'Add Menu Item' : 'Edit Menu Item', style: TextStyle(color: Colors.white, fontSize: 20.sp, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  style: TextStyle(color: Colors.black, fontSize: 15.sp),
                  decoration: InputDecoration(
                    labelText: 'Item Name',
                    labelStyle: TextStyle(color: Colors.black54),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                DropdownButtonFormField<String>(
                  value: category,
                  style: TextStyle(color: Colors.black, fontSize: 15.sp),
                  decoration: InputDecoration(
                    labelText: 'Category',
                    labelStyle: TextStyle(color: Colors.black54),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  dropdownColor: Colors.white,
                  items: ['beverage', 'food', 'snack', 'supplement']
                      .map((cat) => DropdownMenuItem(
                            value: cat,
                            child: Text(cat.toUpperCase(), style: TextStyle(color: Colors.black)),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setDialogState(() => category = value!);
                  },
                ),
                SizedBox(height: 12.h),
                TextFormField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  style: TextStyle(color: Colors.black, fontSize: 15.sp),
                  decoration: InputDecoration(
                    labelText: 'Price (₹)',
                    labelStyle: TextStyle(color: Colors.black54),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                TextFormField(
                  controller: descriptionController,
                  maxLines: 3,
                  style: TextStyle(color: Colors.black, fontSize: 15.sp),
                  decoration: InputDecoration(
                    labelText: 'Description',
                    labelStyle: TextStyle(color: Colors.black54),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                SwitchListTile(
                  title: Text('Available', style: TextStyle(color: Colors.white)),
                  value: available,
                  activeColor: NeonTheme.neonGreen,
                  onChanged: (value) {
                    setDialogState(() => available = value);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: TextStyle(color: NeonTheme.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  final data = {
                    'name': nameController.text,
                    'category': category,
                    'price': double.tryParse(priceController.text) ?? 0.0,
                    'description': descriptionController.text,
                    'visible': available,
                  };
                  
                  if (item == null) {
                    await api.cafeApi.createMenuItem(data);
                    Navigator.pop(context);
                    Get.snackbar('Success', 'Item added successfully', backgroundColor: NeonTheme.bgCard, colorText: Colors.white);
                  } else {
                    await api.cafeApi.updateMenuItem(item['id'] ?? item['_id'], data);
                    Navigator.pop(context);
                    Get.snackbar('Success', 'Item updated successfully', backgroundColor: NeonTheme.bgCard, colorText: Colors.white);
                  }
                  fetchMenu();
                } catch (e) {
                  Get.snackbar('Error', 'Failed to save item: ${e.toString()}');
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: NeonTheme.neonGreen,
                foregroundColor: Colors.black,
              ),
              child: Text(item == null ? 'Add' : 'Update'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredItems = selectedCategory == 'all'
        ? menuItems
        : menuItems.where((item) => item['category'] == selectedCategory).toList();

    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: isLoading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
            : RefreshIndicator(
                onRefresh: fetchMenu,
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
                                Icons.restaurant_menu_rounded,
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
                                    'MENU MANAGEMENT',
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
                            PopupMenuButton<String>(
                              icon: Icon(Icons.filter_list_rounded, color: NeonTheme.neonGreen),
                              color: NeonTheme.bgCard,
                              initialValue: selectedCategory,
                              onSelected: (value) {
                                setState(() => selectedCategory = value);
                              },
                              itemBuilder: (context) => [
                                PopupMenuItem(value: 'all', child: Text('All', style: TextStyle(color: Colors.white))),
                                PopupMenuItem(value: 'beverage', child: Text('Beverages', style: TextStyle(color: Colors.white))),
                                PopupMenuItem(value: 'food', child: Text('Food', style: TextStyle(color: Colors.white))),
                                PopupMenuItem(value: 'snack', child: Text('Snacks', style: TextStyle(color: Colors.white))),
                                PopupMenuItem(value: 'supplement', child: Text('Supplements', style: TextStyle(color: Colors.white))),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Menu Items Grid
                    SliverPadding(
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
                            final item = filteredItems[index];
                            final price = item['price'] ?? 0.0;
                            final priceValue = price is int ? price.toDouble() : (price is double ? price : 0.0);
                            final isAvailable = item['is_available'] ?? item['available'] ?? true;
                            final accentColor = isAvailable ? NeonTheme.neonGreen : NeonTheme.textSecondary;

                            return PremiumCard(
                              padding: EdgeInsets.zero,
                              borderRadius: 20.0,
                              accentColor: accentColor,
                              enableGlow: true,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    height: 120.h,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          accentColor.withOpacity(0.3),
                                          accentColor.withOpacity(0.1),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
                                    ),
                                    child: Center(
                                      child: Icon(
                                        Icons.restaurant_menu_rounded,
                                        size: 60.sp,
                                        color: accentColor,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: EdgeInsets.all(12.w),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item['name']?.toString() ?? 'Unknown',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16.sp,
                                              color: Colors.white,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          SizedBox(height: 4.h),
                                          Text(
                                            (item['category']?.toString() ?? '').toUpperCase(),
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              color: NeonTheme.textSecondary,
                                            ),
                                          ),
                                          Spacer(),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                '₹${priceValue.toStringAsFixed(0)}',
                                                style: TextStyle(
                                                  fontSize: 18.sp,
                                                  fontWeight: FontWeight.bold,
                                                  color: NeonTheme.neonGreen,
                                                ),
                                              ),
                                              Row(
                                                children: [
                                                  IconButton(
                                                    icon: Icon(Icons.edit_rounded, size: 20.sp, color: NeonTheme.neonBlue),
                                                    onPressed: () => showAddItemDialog(item: item),
                                                    padding: EdgeInsets.zero,
                                                    constraints: BoxConstraints(),
                                                  ),
                                                  IconButton(
                                                    icon: Icon(Icons.delete_rounded, size: 20.sp, color: NeonTheme.neonRed),
                                                    onPressed: () => deleteItem(item['id']?.toString() ?? ''),
                                                    padding: EdgeInsets.zero,
                                                    constraints: BoxConstraints(),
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
                          },
                          childCount: filteredItems.length,
                        ),
                      ),
                    ),
                    // Bottom padding for FAB
                    SliverToBoxAdapter(child: SizedBox(height: 80.h)),
                  ],
                ),
              ),
            ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: showAddItemDialog,
        backgroundColor: NeonTheme.neonGreen,
        foregroundColor: Colors.black,
        icon: Icon(Icons.add_rounded, size: 20.sp),
        label: Text('Add Item', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}
