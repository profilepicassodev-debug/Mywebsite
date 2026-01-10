import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/widgets/premium_card.dart';

class EquipmentPage extends StatefulWidget {
  const EquipmentPage({super.key});

  @override
  State<EquipmentPage> createState() => _EquipmentPageState();
}

class _EquipmentPageState extends State<EquipmentPage> {
  List<Map<String, dynamic>> _equipment = [];
  bool _loading = true;
  String _searchQuery = '';
  String _statusFilter = 'all';

  @override
  void initState() {
    super.initState();
    _fetchEquipment();
  }

  Future<void> _fetchEquipment() async {
    setState(() => _loading = true);
    try {
      final params = <String, String>{};
      if (_statusFilter != 'all') params['status'] = _statusFilter;
      final response = await api.equipmentApi.getAll(params: params);
      List<Map<String, dynamic>> equipmentList = [];
      
      if (response is List) {
        equipmentList = List<Map<String, dynamic>>.from(response);
      } else {
        try {
          final mapResponse = response as Map;
          final data = mapResponse['data'];
          if (data != null && data is List) {
            equipmentList = List<Map<String, dynamic>>.from((data as List).map((e) => e as Map<String, dynamic>));
          }
        } catch (e) {
          equipmentList = [];
        }
      }
      
      setState(() {
        _equipment = equipmentList;
        _loading = false;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to load equipment: ${e.toString()}');
      setState(() => _loading = false);
    }
  }

  List<Map<String, dynamic>> get _filteredEquipment {
    var filtered = _equipment;
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((eq) {
        final name = (eq['name'] ?? '').toString().toLowerCase();
        final brand = (eq['brand'] ?? '').toString().toLowerCase();
        final model = (eq['model'] ?? '').toString().toLowerCase();
        final query = _searchQuery.toLowerCase();
        return name.contains(query) || brand.contains(query) || model.contains(query);
      }).toList();
    }
    return filtered;
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'operational':
        return NeonTheme.neonGreen;
      case 'maintenance':
        return NeonTheme.neonYellow;
      case 'out_of_service':
        return NeonTheme.neonRed;
      default:
        return NeonTheme.textTertiary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showEquipmentDialog(),
        backgroundColor: NeonTheme.neonGreen,
        icon: Icon(Icons.add_rounded, color: Colors.black),
        label: Text(
          'New Equipment',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _fetchEquipment,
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
                          color: NeonTheme.warning.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(
                          Icons.fitness_center_rounded,
                          color: NeonTheme.warning,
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
                              'EQUIPMENT',
                              style: NeonTheme.headlineSmall.copyWith(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w900,
                                height: 1.2,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'Manage gym equipment',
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
              // Search and Filter Section
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                  child: Column(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        decoration: BoxDecoration(
                          color: NeonTheme.bgCard,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: NeonTheme.bgCardLight),
                        ),
                        child: TextField(
                          onChanged: (value) => setState(() => _searchQuery = value),
                          style: NeonTheme.bodyMedium,
                          decoration: InputDecoration(
                            hintText: 'Search equipment...',
                            hintStyle: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                            prefixIcon: Icon(Icons.search, color: NeonTheme.neonBlue, size: 22.sp),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                          ),
                        ),
                      ),
                      SizedBox(height: 16.h),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildFilterPill('All', 'all'),
                            SizedBox(width: 12.w),
                            _buildFilterPill('Operational', 'operational'),
                            SizedBox(width: 12.w),
                            _buildFilterPill('Maintenance', 'maintenance'),
                            SizedBox(width: 12.w),
                            _buildFilterPill('Out of Service', 'out_of_service'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Equipment List
              _loading
                  ? SliverFillRemaining(
                      child: Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonGreen),
                          strokeWidth: 3,
                        ),
                      ),
                    )
                  : _filteredEquipment.isEmpty
                      ? SliverFillRemaining(
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.fitness_center_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                SizedBox(height: 20.h),
                                Text(
                                  'No equipment found',
                                  style: TextStyle(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.w700,
                                    color: NeonTheme.textSecondary,
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  'Pull down to refresh',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: NeonTheme.textTertiary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              return Padding(
                                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                child: _buildEquipmentCard(_filteredEquipment[index]),
                              );
                            },
                            childCount: _filteredEquipment.length,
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

  Widget _buildFilterPill(String label, String value) {
    final isActive = _statusFilter == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _statusFilter = value;
        });
        _fetchEquipment();
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingXL, vertical: NeonTheme.spacingMD),
        decoration: BoxDecoration(
          color: isActive ? NeonTheme.neonGreen : NeonTheme.bgCard,
          borderRadius: BorderRadius.circular(100.r),
        ),
        child: Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
            color: isActive ? Colors.black : NeonTheme.textSecondary,
            letterSpacing: 1.0,
          ),
        ),
      ),
    );
  }

  Widget _buildEquipmentCard(Map<String, dynamic> equipment) {
    final status = equipment['status'] ?? 'unknown';
    final statusColor = _getStatusColor(status);
    final subtitle = '${equipment['brand'] ?? ''} ${equipment['model'] ?? ''}'.trim();
    
    return PremiumListCard(
      title: equipment['name'] ?? 'Unknown',
      subtitle: subtitle.isNotEmpty ? subtitle : (equipment['location'] ?? equipment['serial_number'] ?? ''),
      trailing: status.replaceAll('_', ' ').toUpperCase(),
      leadingIcon: Icons.fitness_center_rounded,
      accentColor: statusColor,
      onTap: () => _showEquipmentDialog(equipment: equipment),
      padding: EdgeInsets.all(NeonTheme.spacing2XL),
      customTrailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingSM, vertical: NeonTheme.spacingXS),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Text(
              status.replaceAll('_', ' ').toUpperCase(),
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.w700,
                color: statusColor,
              ),
            ),
          ),
          SizedBox(width: NeonTheme.spacingSM),
          GestureDetector(
            onTap: () => _deleteEquipment(equipment),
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
    );
  }
  
  Future<void> _deleteEquipment(Map<String, dynamic> equipment) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: NeonTheme.bgCard,
        title: Text(
          'DELETE EQUIPMENT',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5),
        ),
        content: Text(
          'Are you sure you want to delete ${equipment['name'] ?? 'this equipment'}? This action cannot be undone.',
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
        await api.equipmentApi.delete(equipment['id'] ?? equipment['_id']);
        Get.snackbar('Success', 'Equipment deleted successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
        _fetchEquipment();
      } catch (e) {
        Get.snackbar('Error', 'Failed to delete equipment: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
      }
    }
  }

  void _showEquipmentDialog({Map<String, dynamic>? equipment}) {
    final nameController = TextEditingController(text: equipment?['name'] ?? '');
    final brandController = TextEditingController(text: equipment?['brand'] ?? '');
    final modelController = TextEditingController(text: equipment?['model'] ?? '');
    final serialNumberController = TextEditingController(text: equipment?['serial_number'] ?? '');
    final locationController = TextEditingController(text: equipment?['location'] ?? '');
    final purchasePriceController = TextEditingController(text: equipment?['purchase_price']?.toString() ?? '');
    final purchaseDateController = TextEditingController(text: equipment?['purchase_date'] ?? '');
    final warrantyExpiryController = TextEditingController(text: equipment?['warranty_expiry'] ?? '');
    final maintenanceNotesController = TextEditingController(text: equipment?['maintenance_notes'] ?? '');
    
    String selectedStatus = equipment?['status'] ?? 'operational';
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
                        equipment == null ? 'CREATE EQUIPMENT' : 'EDIT EQUIPMENT',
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
                      labelText: 'Equipment Name *',
                      labelStyle: TextStyle(color: Colors.black54),
                      prefixIcon: Icon(Icons.fitness_center_rounded, color: Colors.black54),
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
                
                // Brand and Model
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: TextField(
                          controller: brandController,
                          style: TextStyle(color: Colors.black, fontSize: 15.sp),
                          decoration: InputDecoration(
                            labelText: 'Brand *',
                            labelStyle: TextStyle(color: Colors.black54),
                            prefixIcon: Icon(Icons.branding_watermark_rounded, color: Colors.black54),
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
                          controller: modelController,
                          style: TextStyle(color: Colors.black, fontSize: 15.sp),
                          decoration: InputDecoration(
                            labelText: 'Model *',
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
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                
                // Serial Number and Location
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: TextField(
                    controller: serialNumberController,
                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                    decoration: InputDecoration(
                      labelText: 'Serial Number',
                      labelStyle: TextStyle(color: Colors.black54),
                      prefixIcon: Icon(Icons.qr_code_rounded, color: Colors.black54),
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
                
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: TextField(
                    controller: locationController,
                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                    decoration: InputDecoration(
                      labelText: 'Location *',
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
                SizedBox(height: 16.h),
                
                // Status
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: DropdownButtonFormField<String>(
                    value: selectedStatus,
                    decoration: InputDecoration(
                      labelText: 'Status *',
                      labelStyle: TextStyle(color: Colors.black54),
                      prefixIcon: Icon(Icons.info_rounded, color: Colors.black54),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    dropdownColor: Colors.white,
                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                    items: ['operational', 'maintenance', 'out_of_service'].map((status) {
                      return DropdownMenuItem(
                        value: status,
                        child: Text(status[0].toUpperCase() + status.substring(1).replaceAll('_', ' ')),
                      );
                    }).toList(),
                    onChanged: (value) => setState(() => selectedStatus = value ?? 'operational'),
                  ),
                ),
                SizedBox(height: 16.h),
                
                // Purchase Date and Price
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: TextField(
                          controller: purchaseDateController,
                          readOnly: true,
                          style: TextStyle(color: Colors.black, fontSize: 15.sp),
                          decoration: InputDecoration(
                            labelText: 'Purchase Date',
                            labelStyle: TextStyle(color: Colors.black54),
                            prefixIcon: Icon(Icons.calendar_today_rounded, color: Colors.black54),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16.r),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.95),
                            suffixIcon: IconButton(
                              icon: Icon(Icons.event_rounded, color: Colors.black54),
                              onPressed: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime(2000),
                                  lastDate: DateTime.now(),
                                );
                                if (picked != null) {
                                  purchaseDateController.text = '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                                }
                              },
                            ),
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
                          controller: purchasePriceController,
                          keyboardType: TextInputType.number,
                          style: TextStyle(color: Colors.black, fontSize: 15.sp),
                          decoration: InputDecoration(
                            labelText: 'Purchase Price',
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
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                
                // Warranty Expiry
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: TextField(
                    controller: warrantyExpiryController,
                    readOnly: true,
                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                    decoration: InputDecoration(
                      labelText: 'Warranty Expiry',
                      labelStyle: TextStyle(color: Colors.black54),
                      prefixIcon: Icon(Icons.shield_rounded, color: Colors.black54),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.95),
                      suffixIcon: IconButton(
                        icon: Icon(Icons.event_rounded, color: Colors.black54),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime(2050),
                          );
                          if (picked != null) {
                            warrantyExpiryController.text = '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                          }
                        },
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                
                // Maintenance Notes
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: TextField(
                    controller: maintenanceNotesController,
                    maxLines: 3,
                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                    decoration: InputDecoration(
                      labelText: 'Maintenance Notes',
                      labelStyle: TextStyle(color: Colors.black54),
                      prefixIcon: Padding(
                        padding: EdgeInsets.only(bottom: 40.h),
                        child: Icon(Icons.note_rounded, color: Colors.black54),
                      ),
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
                          if (nameController.text.trim().isEmpty || brandController.text.trim().isEmpty || modelController.text.trim().isEmpty || locationController.text.trim().isEmpty) {
                            Get.snackbar('Error', 'Name, brand, model, and location are required', backgroundColor: NeonTheme.error, colorText: Colors.white);
                            return;
                          }
                          
                          setState(() => isSaving = true);
                          try {
                            final data = {
                              'name': nameController.text.trim(),
                              'brand': brandController.text.trim(),
                              'model': modelController.text.trim(),
                              'location': locationController.text.trim(),
                              'status': selectedStatus,
                            };
                            if (serialNumberController.text.trim().isNotEmpty) {
                              data['serial_number'] = serialNumberController.text.trim();
                            }
                            if (purchaseDateController.text.trim().isNotEmpty) {
                              data['purchase_date'] = purchaseDateController.text.trim();
                            }
                            if (purchasePriceController.text.trim().isNotEmpty) {
                              data['purchase_price'] = (double.tryParse(purchasePriceController.text.trim()) ?? 0.0).toString();
                            }
                            if (warrantyExpiryController.text.trim().isNotEmpty) {
                              data['warranty_expiry'] = warrantyExpiryController.text.trim();
                            }
                            if (maintenanceNotesController.text.trim().isNotEmpty) {
                              data['maintenance_notes'] = maintenanceNotesController.text.trim();
                            }
                            
                            if (equipment == null) {
                              await api.equipmentApi.create(data);
                              Get.snackbar('Success', 'Equipment created successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
                            } else {
                              await api.equipmentApi.update(equipment['id'], data);
                              Get.snackbar('Success', 'Equipment updated successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
                            }
                            Get.back();
                            _fetchEquipment();
                          } catch (e) {
                            Get.snackbar('Error', 'Failed to save equipment: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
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
                            : Text(equipment == null ? 'Create' : 'Update', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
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

