import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';

class MassageStockPage extends StatefulWidget {
  const MassageStockPage({super.key});

  @override
  State<MassageStockPage> createState() => _MassageStockPageState();
}

class _MassageStockPageState extends State<MassageStockPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _stockItems = [];
  final _formKey = GlobalKey<FormState>();
  final _itemNameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _unitController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchStock();
  }

  Future<void> _fetchStock() async {
    setState(() => _loading = true);
    try {
      final response = await _apiService.get('/pt-manager/massage/stock');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _stockItems = List<Map<String, dynamic>>.from(data['data'] ?? data ?? []);
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch stock');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _addStockItem() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final response = await _apiService.post(
        '/pt-manager/massage/stock',
        body: {
          'item_name': _itemNameController.text,
          'quantity': int.tryParse(_quantityController.text) ?? 0,
          'unit': _unitController.text,
          'notes': _notesController.text,
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Stock item added');
        setState(() {
          _showForm = false;
          _itemNameController.clear();
          _quantityController.clear();
          _unitController.clear();
          _notesController.clear();
        });
        _fetchStock();
      } else {
        Get.snackbar('Error', 'Failed to add stock item');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to add stock item');
    }
  }

  @override
  Widget build(BuildContext context) {
    final lowStockItems = _stockItems.where((item) {
      final quantity = int.tryParse(item['quantity']?.toString() ?? '0') ?? 0;
      return quantity < 10;
    }).length;

    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => _showForm = !_showForm),
        backgroundColor: NeonTheme.neonPink,
        child: Icon(_showForm ? Icons.close_rounded : Icons.add_rounded, color: Colors.white),
      ),
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonPink))
            : RefreshIndicator(
                onRefresh: _fetchStock,
                color: NeonTheme.neonPink,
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
                                color: NeonTheme.neonPink.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.inventory_2_rounded,
                                color: NeonTheme.neonPink,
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
                                    'MASSAGE STOCK',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage massage stock items',
                                    style: NeonTheme.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Stats Card
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: PremiumCard(
                          padding: EdgeInsets.all(20.w),
                          borderRadius: 20.0,
                          accentColor: NeonTheme.neonYellow,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Low Stock Items',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      color: NeonTheme.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 8.h),
                                  Text(
                                    '$lowStockItems',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 32.sp,
                                      color: NeonTheme.neonYellow,
                                    ),
                                  ),
                                ],
                              ),
                              Icon(
                                Icons.warning_rounded,
                                size: 48.sp,
                                color: NeonTheme.neonYellow,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Add Stock Form
                    if (_showForm)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                          child: PremiumCard(
                            padding: EdgeInsets.all(20.w),
                            borderRadius: 20.0,
                            accentColor: NeonTheme.neonPink,
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Add Stock Item',
                                    style: TextStyle(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(height: 20.h),
                                  _buildFormField(
                                    controller: _itemNameController,
                                    label: 'Item Name *',
                                    icon: Icons.inventory_2_rounded,
                                    validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                                  ),
                                  _buildFormField(
                                    controller: _quantityController,
                                    label: 'Quantity *',
                                    icon: Icons.numbers_rounded,
                                    keyboardType: TextInputType.number,
                                    validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                                  ),
                                  _buildFormField(
                                    controller: _unitController,
                                    label: 'Unit *',
                                    icon: Icons.straighten_rounded,
                                    validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                                  ),
                                  _buildFormField(
                                    controller: _notesController,
                                    label: 'Notes',
                                    icon: Icons.note_rounded,
                                    maxLines: 3,
                                  ),
                                  SizedBox(height: 20.h),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: _addStockItem,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: NeonTheme.neonPink,
                                            foregroundColor: Colors.white,
                                            padding: EdgeInsets.symmetric(vertical: 14.h),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                                          ),
                                          child: Text('Add Item', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                                        ),
                                      ),
                                      SizedBox(width: 12.w),
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: () => setState(() => _showForm = false),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: NeonTheme.bgCardLight,
                                            foregroundColor: Colors.white,
                                            padding: EdgeInsets.symmetric(vertical: 14.h),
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
                    // Stock Items List
                    ...(_stockItems.isEmpty
                        ? [
                            SliverFillRemaining(
                              child: Center(
                                child: Padding(
                                  padding: EdgeInsets.all(40.w),
                                  child: PremiumCard(
                                    padding: EdgeInsets.all(40.w),
                                    borderRadius: 20.0,
                                    accentColor: NeonTheme.neonPink,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.inventory_2_outlined, size: 80.sp, color: NeonTheme.textTertiary),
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
                            ),
                          ]
                        : [
                            SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final item = _stockItems[index];
                                  final itemName = item['item_name'] ?? 'Unknown';
                                  final quantity = item['quantity'] ?? 0;
                                  final unit = item['unit'] ?? '';
                                  final isLowStock = (quantity as int) < 10;
                                  final subtitle = '$quantity $unit${isLowStock ? ' • Low Stock' : ''}';

                                  return Padding(
                                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                    child: PremiumListCard(
                                      title: itemName,
                                      subtitle: subtitle,
                                      leadingIcon: Icons.inventory_2_rounded,
                                      accentColor: isLowStock ? NeonTheme.neonYellow : NeonTheme.neonPink,
                                      padding: EdgeInsets.all(20.w),
                                    ),
                                  );
                                },
                                childCount: _stockItems.length,
                              ),
                            ),
                          ]),
                    // Bottom padding for FAB
                    SliverToBoxAdapter(child: SizedBox(height: 80.h)),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: NeonTheme.bgCardLight),
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        maxLines: maxLines,
        style: NeonTheme.bodyMedium,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
          prefixIcon: Icon(icon, color: NeonTheme.neonPink, size: 22.sp),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 14.h),
        ),
      ),
    );
  }
}