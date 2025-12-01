import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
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

    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Massage Stock',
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
                      Expanded(
                        child: StatCard(
                          title: 'Total Items',
                          value: '${_stockItems.length}',
                          icon: Icons.inventory,
                          color: AppTheme.primaryBlue,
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
                  if (_showForm)
                    GlassCard.strong(
                      padding: EdgeInsets.all(20.w),
                      margin: EdgeInsets.only(bottom: 16.h),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Add Stock Item',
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
                              prefixIcon: Icons.inventory_2,
                            ),
                            SizedBox(height: 16.h),
                            Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: GlassTextField(
                                    label: 'Quantity *',
                                    controller: _quantityController,
                                    hintText: 'Enter quantity',
                                    keyboardType: TextInputType.number,
                                    prefixIcon: Icons.numbers,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: GlassTextField(
                                    label: 'Unit',
                                    controller: _unitController,
                                    hintText: 'e.g., ml, kg',
                                    prefixIcon: Icons.scale,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Notes',
                              controller: _notesController,
                              hintText: 'Additional notes',
                              prefixIcon: Icons.note,
                              maxLines: 3,
                            ),
                            SizedBox(height: 20.h),
                            Row(
                              children: [
                                Expanded(
                                  child: GlassButton.primary(
                                    label: 'Add Item',
                                    onPressed: _addStockItem,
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
                    'Stock Items',
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (_stockItems.isEmpty)
                    GlassCard.strong(
                      padding: EdgeInsets.all(40.w),
                      child: Column(
                        children: [
                          Icon(Icons.inventory_2_outlined, size: 64.sp, color: AppTheme.mediumGray),
                          SizedBox(height: 16.h),
                          Text(
                            'No stock items',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.darkGray,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._stockItems.map((item) => _buildStockCard(item)),
                ],
              ),
            ),
    );
  }

  Widget _buildStockCard(Map<String, dynamic> item) {
    final quantity = int.tryParse(item['quantity']?.toString() ?? '0') ?? 0;
    final isLowStock = quantity < 10;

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
                  '${item['quantity'] ?? 0} ${item['unit'] ?? ''}',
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
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _itemNameController.dispose();
    _quantityController.dispose();
    _unitController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}

