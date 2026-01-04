import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';

class AssetChecklistPage extends StatefulWidget {
  const AssetChecklistPage({super.key});

  @override
  State<AssetChecklistPage> createState() => _AssetChecklistPageState();
}

class _AssetChecklistPageState extends State<AssetChecklistPage> {
  List<Map<String, dynamic>> _checklistItems = [];
  List<Map<String, dynamic>> _filteredItems = [];
  bool _loading = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchChecklist();
    _searchController.addListener(() {
      _onSearchChanged(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchChecklist() async {
    setState(() => _loading = true);
    try {
      final apiService = api.ApiService();
      final response = await apiService.get('/cafe/asset-checklist');
      final data = apiService.handleResponse(response);
      List<Map<String, dynamic>> itemsList = [];
      if (data is Map<String, dynamic>) {
        final itemsData = data['data'];
        if (itemsData is List) {
          itemsList = (itemsData as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      } else if (data is List) {
        itemsList = (data as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      }
      setState(() {
        _checklistItems = itemsList;
        _filteredItems = itemsList;
      });
    } catch (e) {
      print('❌ Error fetching asset checklist: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to fetch checklist. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      if (mounted) {
        setState(() {
          _checklistItems = [];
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
        _filteredItems = _checklistItems;
      } else {
        _filteredItems = _checklistItems.where((item) {
          final name = (item['name'] ?? '').toString().toLowerCase();
          final status = (item['status'] ?? '').toString().toLowerCase();
          final searchLower = query.toLowerCase();
          return name.contains(searchLower) || status.contains(searchLower);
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
          'Asset Checklist',
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.add_rounded, color: NeonTheme.neonGreen),
            onPressed: () => _showChecklistDialog(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showChecklistDialog(),
        backgroundColor: NeonTheme.neonGreen,
        child: Icon(Icons.add_rounded, color: Colors.black, size: 28.sp),
      ),
      body: _loading
          ? Center(
              child: CircularProgressIndicator(color: NeonTheme.neonGreen),
            )
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(100.r),
                    ),
                    child: TextField(
                      controller: _searchController,
                      style: TextStyle(color: Colors.black, fontSize: 15.sp, fontWeight: FontWeight.w500),
                      decoration: InputDecoration(
                        hintText: 'Search checklist...',
                        hintStyle: TextStyle(color: Colors.black54, fontSize: 15.sp),
                        prefixIcon: Icon(Icons.search_rounded, color: Colors.black, size: 22.sp),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: _filteredItems.isEmpty
                      ? Center(
                          child: Container(
                            padding: EdgeInsets.all(40.w),
                            decoration: NeonTheme.modernCard(),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.checklist_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                                SizedBox(height: 16.h),
                                Text(
                                  'No checklist items found',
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
                          onRefresh: _fetchChecklist,
                          color: NeonTheme.neonGreen,
                          backgroundColor: NeonTheme.bgCard,
                          child: ListView.builder(
                            itemCount: _filteredItems.length,
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            itemBuilder: (context, index) {
                              return _buildChecklistCard(_filteredItems[index]);
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildChecklistCard(Map<String, dynamic> item) {
    final isChecked = item['checked'] == true || item['status'] == 'checked';
    final accentColor = isChecked ? NeonTheme.neonGreen : NeonTheme.neonBlue;

    return GestureDetector(
      onTap: () => _showChecklistDialog(checklistItem: item),
      child: Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: NeonTheme.modernCard(accentColor: accentColor),
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            decoration: NeonTheme.iconContainer(accentColor),
            child: Icon(
              isChecked ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
              color: accentColor,
              size: 24.sp,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['name'] ?? 'Unknown',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16.sp,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Status: ${item['status'] ?? 'N/A'}',
                  style: TextStyle(
                    color: NeonTheme.textSecondary,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }

  void _showChecklistDialog({Map<String, dynamic>? checklistItem}) {
    final nameController = TextEditingController(text: checklistItem?['name'] ?? '');
    String selectedStatus = checklistItem?['status'] ?? 'pending';
    bool isChecked = checklistItem?['checked'] == true || checklistItem?['status'] == 'checked' || false;
    bool isSaving = false;

    Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setState) => Container(
          padding: EdgeInsets.all(24.w),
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
                        checklistItem == null ? 'ADD CHECKLIST ITEM' : 'EDIT CHECKLIST ITEM',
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
                    items: ['pending', 'checked', 'in_progress', 'completed'].map((status) {
                      return DropdownMenuItem(
                        value: status,
                        child: Text(status[0].toUpperCase() + status.substring(1).replaceAll('_', ' ')),
                      );
                    }).toList(),
                    onChanged: (value) => setState(() {
                      selectedStatus = value ?? 'pending';
                      isChecked = value == 'checked' || value == 'completed';
                    }),
                  ),
                ),
                SizedBox(height: 16.h),
                
                // Checked Status
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: NeonTheme.bgCardLight,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Row(
                    children: [
                      Checkbox(
                        value: isChecked,
                        onChanged: (val) => setState(() {
                          isChecked = val ?? false;
                          if (isChecked) {
                            selectedStatus = 'checked';
                          }
                        }),
                        activeColor: NeonTheme.neonGreen,
                      ),
                      Text('Checked', style: TextStyle(fontSize: 14.sp, color: Colors.white)),
                    ],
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
                          if (nameController.text.trim().isEmpty) {
                            Get.snackbar('Error', 'Item name is required', backgroundColor: NeonTheme.error, colorText: Colors.white);
                            return;
                          }
                          
                          setState(() => isSaving = true);
                          try {
                            final data = {
                              'name': nameController.text.trim(),
                              'status': selectedStatus,
                              'checked': isChecked,
                            };
                            
                            final apiService = api.ApiService();
                            if (checklistItem == null) {
                              await apiService.post('/cafe/asset-checklist', body: data);
                              Get.snackbar('Success', 'Checklist item created successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
                            } else {
                              await apiService.patch('/cafe/asset-checklist/${checklistItem['id']}', body: data);
                              Get.snackbar('Success', 'Checklist item updated successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
                            }
                            Get.back();
                            _fetchChecklist();
                          } catch (e) {
                            Get.snackbar('Error', 'Failed to save checklist item: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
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
                            : Text(checklistItem == null ? 'Create' : 'Update', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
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
