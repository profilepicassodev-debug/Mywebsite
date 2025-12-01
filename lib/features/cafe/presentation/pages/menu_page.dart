import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  final ApiService _apiService = ApiService();
  List<Map<String, dynamic>> _menuItems = [];
  List<Map<String, dynamic>> _filteredItems = [];
  bool _loading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchMenu();
  }

  Future<void> _fetchMenu() async {
    setState(() => _loading = true);
    try {
      final response = await _apiService.get('/cafe/menu');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final itemsList = List<Map<String, dynamic>>.from(data is List ? data : (data['data'] ?? []));
        setState(() {
          _menuItems = itemsList;
          _filteredItems = itemsList;
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch menu');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredItems = _menuItems;
      } else {
        _filteredItems = _menuItems.where((item) {
          final name = (item['name'] ?? '').toString().toLowerCase();
          final description = (item['description'] ?? '').toString().toLowerCase();
          final searchLower = query.toLowerCase();
          return name.contains(searchLower) || description.contains(searchLower);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Menu',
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
            onPressed: () {
        // TODO: Add menu item
      },
          ),
        ],
      ),
      body: _loading
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: GlassTextField(
                    controller: TextEditingController(text: _searchQuery),
                    hintText: 'Search menu...',
                    prefixIcon: Icons.search,
                    onChanged: _onSearchChanged,
                  ),
                ),
                Expanded(
                  child: _filteredItems.isEmpty
                      ? Center(
                          child: GlassCard.strong(
                            padding: EdgeInsets.all(40.w),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.restaurant_outlined, size: 64.sp, color: AppTheme.mediumGray),
                                SizedBox(height: 16.h),
                                Text(
                                  'No menu items found',
                                  style: AppTheme.titleMedium.copyWith(
                                    color: AppTheme.darkGray,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchMenu,
                          color: AppTheme.primaryBlue,
                          child: ListView.builder(
                            itemCount: _filteredItems.length,
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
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
                  AppTheme.primaryBlue.withValues(alpha: 0.3),
                  AppTheme.primaryBlue.withValues(alpha: 0.1),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.restaurant, color: AppTheme.primaryBlue, size: 24.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['name'] ?? 'Unknown',
                  style: AppTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 16.sp,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  item['description'] ?? '',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.darkGray,
                    fontSize: 12.sp,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Text(
            '₹${item['price'] ?? '0'}',
            style: AppTheme.titleMedium.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 18.sp,
              color: AppTheme.primaryBlue,
            ),
          ),
        ],
      ),
    );
  }
}
