import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class SupplementsPage extends StatefulWidget {
  const SupplementsPage({super.key});

  @override
  State<SupplementsPage> createState() => _SupplementsPageState();
}

class _SupplementsPageState extends State<SupplementsPage> {
  List<Map<String, dynamic>> _supplements = [];
  List<Map<String, dynamic>> _filteredSupplements = [];
  bool _loading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchSupplements();
    _searchController.addListener(() {
      _onSearchChanged(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchSupplements() async {
    setState(() => _loading = true);
    try {
      final supplementsList = await api.nutritionistApi.getSupplements();
      final List<Map<String, dynamic>> processedSupplements = (supplementsList as List).map((item) {
        if (item is Map<String, dynamic>) return item;
        return <String, dynamic>{};
      }).where((item) => item.isNotEmpty).cast<Map<String, dynamic>>().toList();
      
      setState(() {
        _supplements = processedSupplements;
        _filteredSupplements = processedSupplements;
      });
    } catch (e) {
      print('❌ Error fetching supplements: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to fetch supplements. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      if (mounted) {
        setState(() {
          _supplements = [];
          _filteredSupplements = [];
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
      if (query.isEmpty) {
        _filteredSupplements = _supplements;
      } else {
        _filteredSupplements = _supplements.where((supplement) {
          final name = (supplement['name'] ?? '').toString().toLowerCase();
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
        title: Text(
          'Supplements',
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.add_rounded, color: NeonTheme.neonGreen),
            onPressed: () => _showSupplementDialog(),
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(NeonTheme.spacingLG),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(100.r),
                    ),
                    child: TextField(
                      controller: _searchController,
                      style: TextStyle(color: Colors.black, fontSize: 15.sp, fontWeight: FontWeight.w500),
                      decoration: InputDecoration(
                        hintText: 'Search supplements...',
                        hintStyle: TextStyle(color: Colors.black54, fontSize: 15.sp),
                        prefixIcon: Icon(Icons.search_rounded, color: Colors.black, size: 22.sp),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG, vertical: NeonTheme.spacingMD),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: _filteredSupplements.isEmpty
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
                                Icon(Icons.medication_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                                SizedBox(height: NeonTheme.spacingLG),
                                Text(
                                  'No supplements found',
                                  style: TextStyle(fontSize: 16.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchSupplements,
                          color: NeonTheme.neonGreen,
                          backgroundColor: NeonTheme.bgCard,
                          child: ListView.builder(
                            itemCount: _filteredSupplements.length,
                            padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG),
                            itemBuilder: (context, index) {
                              return _buildSupplementCard(_filteredSupplements[index]);
                            },
                          ),
                        ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showSupplementDialog(),
        backgroundColor: NeonTheme.neonGreen,
        child: Icon(Icons.add_rounded, color: Colors.black, size: 28.sp),
      ),
    );
  }

  Widget _buildSupplementCard(Map<String, dynamic> supplement) {
    final name = supplement['name'] ?? 'Unknown';
    final stock = supplement['stock'] ?? supplement['quantity'] ?? 0;
    final price = supplement['price'] ?? 0.0;
    final priceValue = price is int ? price.toDouble() : (price is double ? price : 0.0);
    
    String subtitle = 'Stock: $stock';
    if (priceValue > 0) {
      subtitle += ' • Price: ₹${priceValue.toStringAsFixed(0)}';
    }

    return Padding(
      padding: EdgeInsets.only(bottom: NeonTheme.spacingMD),
      child: PremiumListCard(
        title: name,
        subtitle: subtitle,
        leadingIcon: Icons.medication_rounded,
        accentColor: NeonTheme.neonBlue,
        onTap: () => _showSupplementDialog(supplement: supplement),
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
                color: NeonTheme.neonBlue,
              ),
            ),
            SizedBox(height: NeonTheme.spacingXS),
            Text(
              'Stock: $stock',
              style: TextStyle(
                fontSize: 10.sp,
                color: NeonTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSupplementDialog({Map<String, dynamic>? supplement}) {
    final nameController = TextEditingController(text: supplement?['name'] ?? '');
    final quantityController = TextEditingController(text: supplement?['quantity']?.toString() ?? supplement?['stock']?.toString() ?? '');
    final priceController = TextEditingController(text: supplement?['price']?.toString() ?? '');
    final reorderLevelController = TextEditingController(text: supplement?['reorder_level']?.toString() ?? '10');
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
                        supplement == null ? 'ADD SUPPLEMENT' : 'EDIT SUPPLEMENT',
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
                      labelText: 'Supplement Name *',
                      labelStyle: TextStyle(color: Colors.black54),
                      prefixIcon: Icon(Icons.medication_rounded, color: Colors.black54),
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
                
                // Quantity/Stock
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: TextField(
                    controller: quantityController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                    decoration: InputDecoration(
                      labelText: 'Quantity/Stock *',
                      labelStyle: TextStyle(color: Colors.black54),
                      prefixIcon: Icon(Icons.inventory_2_rounded, color: Colors.black54),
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
                          if (nameController.text.trim().isEmpty || 
                              quantityController.text.trim().isEmpty || 
                              priceController.text.trim().isEmpty) {
                            Get.snackbar('Error', 'Name, quantity, and price are required', backgroundColor: NeonTheme.error, colorText: Colors.white);
                            return;
                          }
                          
                          setState(() => isSaving = true);
                          try {
                            final data = {
                              'name': nameController.text.trim(),
                              'quantity': int.tryParse(quantityController.text.trim()) ?? 0,
                              'price': double.tryParse(priceController.text.trim()) ?? 0.0,
                            };
                            if (reorderLevelController.text.trim().isNotEmpty) {
                              data['reorder_level'] = int.tryParse(reorderLevelController.text.trim()) ?? 10;
                            }
                            
                            if (supplement == null) {
                              await api.nutritionistApi.createSupplement(data);
                              Get.snackbar('Success', 'Supplement added successfully', backgroundColor: NeonTheme.neonGreen, colorText: Colors.black);
                            } else {
                              await api.nutritionistApi.updateSupplement(supplement['id'] ?? supplement['_id'], data);
                              Get.snackbar('Success', 'Supplement updated successfully', backgroundColor: NeonTheme.neonGreen, colorText: Colors.black);
                            }
                            Get.back();
                            _fetchSupplements();
                          } catch (e) {
                            Get.snackbar('Error', 'Failed to save supplement: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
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
                            : Text(supplement == null ? 'Add' : 'Update', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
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

  Future<void> _deleteSupplement(Map<String, dynamic> supplement) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: NeonTheme.bgCard,
        title: Text(
          'DELETE SUPPLEMENT',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5),
        ),
        content: Text(
          'Are you sure you want to delete ${supplement['name'] ?? 'this supplement'}? This action cannot be undone.',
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
        await api.nutritionistApi.deleteSupplement(supplement['id'] ?? supplement['_id']);
        Get.snackbar('Success', 'Supplement deleted successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
        _fetchSupplements();
      } catch (e) {
        Get.snackbar('Error', 'Failed to delete supplement: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
      }
    }
  }
}
