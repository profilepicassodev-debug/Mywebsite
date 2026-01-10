import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/widgets/premium_card.dart';

class LocationsPage extends StatefulWidget {
  const LocationsPage({super.key});

  @override
  State<LocationsPage> createState() => _LocationsPageState();
}

class _LocationsPageState extends State<LocationsPage> {
  List<Map<String, dynamic>> _locations = [];
  bool _loading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchLocations();
  }

  Future<void> _fetchLocations() async {
    setState(() => _loading = true);
    try {
      final response = await api.locationsApi.getAll();
      List<Map<String, dynamic>> locationsList = [];
      
      if (response is List) {
        locationsList = List<Map<String, dynamic>>.from((response as List).map((e) => e as Map<String, dynamic>));
      } else {
        try {
          final mapResponse = response as Map;
          final data = mapResponse['data'];
          if (data != null && data is List) {
            locationsList = List<Map<String, dynamic>>.from((data as List).map((e) => e as Map<String, dynamic>));
          }
        } catch (e) {
          locationsList = [];
        }
      }
      
      setState(() {
        _locations = locationsList;
        _loading = false;
      });
    } catch (e) {
      print('❌ Error fetching locations: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to load locations. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      if (mounted) {
        setState(() {
          _locations = [];
          _loading = false;
        });
      }
    }
  }

  List<Map<String, dynamic>> get _filteredLocations {
    if (_searchQuery.isEmpty) return _locations;
    return _locations.where((loc) {
      final name = (loc['name'] ?? '').toString().toLowerCase();
      final city = (loc['city'] ?? '').toString().toLowerCase();
      final address = (loc['address'] ?? '').toString().toLowerCase();
      final query = _searchQuery.toLowerCase();
      return name.contains(query) || city.contains(query) || address.contains(query);
    }).toList();
  }

  void _showLocationDialog({Map<String, dynamic>? location}) {
    final nameController = TextEditingController(text: location?['name'] ?? '');
    final addressController = TextEditingController(text: location?['address'] ?? '');
    final cityController = TextEditingController(text: location?['city'] ?? '');
    final stateController = TextEditingController(text: location?['state'] ?? '');
    final countryController = TextEditingController(text: location?['country'] ?? 'India');
    final phoneController = TextEditingController(text: location?['phone'] ?? '');
    final emailController = TextEditingController(text: location?['email'] ?? '');
    bool isActive = location?['is_active'] ?? true;

    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(NeonTheme.spacing2XL),
        decoration: BoxDecoration(
          color: NeonTheme.bgCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                location == null ? 'ADD LOCATION' : 'EDIT LOCATION',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 20.sp,
                  color: Colors.white,
                  letterSpacing: 2.0,
                ),
              ),
              SizedBox(height: NeonTheme.spacing2XL),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: TextFormField(
                  controller: nameController,
                  style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                  decoration: InputDecoration(
                    labelText: 'Location Name',
                    labelStyle: TextStyle(color: NeonTheme.textSecondary),
                    prefixIcon: Icon(Icons.location_city_rounded, color: NeonTheme.textSecondary),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16.r),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.95),
                  ),
                ),
              ),
              SizedBox(height: NeonTheme.spacingLG),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: TextFormField(
                  controller: addressController,
                  maxLines: 2,
                  style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                  decoration: InputDecoration(
                    labelText: 'Address',
                    labelStyle: TextStyle(color: NeonTheme.textSecondary),
                    prefixIcon: Icon(Icons.home_rounded, color: NeonTheme.textSecondary),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16.r),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.95),
                  ),
                ),
              ),
              SizedBox(height: NeonTheme.spacingLG),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: TextFormField(
                        controller: cityController,
                        style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                        decoration: InputDecoration(
                          labelText: 'City',
                          labelStyle: TextStyle(color: NeonTheme.textSecondary),
                          prefixIcon: Icon(Icons.location_city_rounded, color: NeonTheme.textSecondary),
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
                  SizedBox(width: NeonTheme.spacingMD),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: TextFormField(
                        controller: stateController,
                        style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                        decoration: InputDecoration(
                          labelText: 'State',
                          labelStyle: TextStyle(color: NeonTheme.textSecondary),
                          prefixIcon: Icon(Icons.map_rounded, color: NeonTheme.textSecondary),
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
              SizedBox(height: NeonTheme.spacingLG),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: TextFormField(
                  controller: countryController,
                  style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                  decoration: InputDecoration(
                    labelText: 'Country',
                    labelStyle: TextStyle(color: NeonTheme.textSecondary),
                    prefixIcon: Icon(Icons.public_rounded, color: NeonTheme.textSecondary),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16.r),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.95),
                  ),
                ),
              ),
              SizedBox(height: NeonTheme.spacingLG),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: TextFormField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                        decoration: InputDecoration(
                          labelText: 'Phone',
                          labelStyle: TextStyle(color: NeonTheme.textSecondary),
                          prefixIcon: Icon(Icons.phone_rounded, color: NeonTheme.textSecondary),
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
                  SizedBox(width: NeonTheme.spacingMD),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                        decoration: InputDecoration(
                          labelText: 'Email',
                          labelStyle: TextStyle(color: NeonTheme.textSecondary),
                          prefixIcon: Icon(Icons.email_rounded, color: NeonTheme.textSecondary),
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
              SizedBox(height: NeonTheme.spacingLG),
              Container(
                padding: EdgeInsets.all(NeonTheme.spacingLG),
                decoration: BoxDecoration(
                  color: NeonTheme.bgCard,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Row(
                  children: [
                    Checkbox(
                      value: isActive,
                      onChanged: (val) => setState(() => isActive = val ?? true),
                      activeColor: NeonTheme.neonGreen,
                    ),
                    Text('Location is active', style: TextStyle(fontSize: 14.sp, color: Colors.white)),
                  ],
                ),
              ),
              SizedBox(height: NeonTheme.spacing2XL),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Get.back(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: NeonTheme.bgCardLight,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: NeonTheme.spacingMD),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.close_rounded, size: 18.sp),
                          SizedBox(width: NeonTheme.spacingSM),
                          Text('Cancel', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: NeonTheme.spacingMD),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        try {
                          final data = {
                            'name': nameController.text.trim(),
                            'address': addressController.text.trim(),
                            'city': cityController.text.trim(),
                            'state': stateController.text.trim(),
                            'country': countryController.text.trim(),
                            'phone': phoneController.text.trim(),
                            'email': emailController.text.trim(),
                            'is_active': isActive,
                          };

                          if (location == null) {
                            await api.locationsApi.create(data);
                            Get.snackbar('Success', 'Location created successfully');
                          } else {
                            await api.locationsApi.update(location['id'], data);
                            Get.snackbar('Success', 'Location updated successfully');
                          }
                          Get.back();
                          _fetchLocations();
                        } catch (e) {
                          Get.snackbar('Error', 'Failed to save location: ${e.toString()}');
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: NeonTheme.neonGreen,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: NeonTheme.spacingMD),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(location == null ? Icons.add_rounded : Icons.save_rounded, size: 18.sp),
                          SizedBox(width: NeonTheme.spacingSM),
                          Text(location == null ? 'Create' : 'Update', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  void _deleteLocation(Map<String, dynamic> location) {
    Get.dialog(
      AlertDialog(
        backgroundColor: NeonTheme.bgCard,
        title: Text('DELETE LOCATION', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        content: Text(
          'Are you sure you want to delete ${location['name']}?',
          style: TextStyle(color: NeonTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('CANCEL', style: TextStyle(color: NeonTheme.textSecondary, fontWeight: FontWeight.w700)),
          ),
          TextButton(
            onPressed: () async {
              try {
                await api.locationsApi.delete(location['id']);
                Get.back();
                Get.snackbar('Success', 'Location deleted successfully');
                _fetchLocations();
              } catch (e) {
                Get.snackbar('Error', 'Failed to delete location: ${e.toString()}');
              }
            },
            child: Text('DELETE', style: TextStyle(color: NeonTheme.neonRed, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showLocationDialog(),
        backgroundColor: NeonTheme.neonGreen,
        icon: Icon(Icons.add_rounded, color: Colors.black),
        label: Text(
          'New Location',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _fetchLocations,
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
                          color: NeonTheme.neonPurple.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(
                          Icons.location_city_rounded,
                          color: NeonTheme.neonPurple,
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
                              'LOCATIONS',
                              style: NeonTheme.headlineSmall.copyWith(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w900,
                                height: 1.2,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'Manage all locations',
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
                      onChanged: (value) => setState(() => _searchQuery = value),
                      style: NeonTheme.bodyMedium,
                      decoration: InputDecoration(
                        hintText: 'Search locations...',
                        hintStyle: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                        prefixIcon: Icon(Icons.search, color: NeonTheme.neonBlue, size: 22.sp),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                      ),
                    ),
                  ),
                ),
              ),
              // Locations List
              _loading
                  ? SliverFillRemaining(
                      child: Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonGreen),
                          strokeWidth: 3,
                        ),
                      ),
                    )
                  : _filteredLocations.isEmpty
                      ? SliverFillRemaining(
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.location_off_rounded, size: 80.sp, color: NeonTheme.textTertiary),
                                SizedBox(height: 20.h),
                                Text(
                                  'No locations found',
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
                              final location = _filteredLocations[index];
                              return Padding(
                                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                child: _buildLocationCard(location),
                              );
                            },
                            childCount: _filteredLocations.length,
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

  Widget _buildLocationCard(Map<String, dynamic> location) {
    final isActive = location['is_active'] ?? false;
    final statusColor = isActive ? NeonTheme.neonGreen : NeonTheme.neonRed;
    final address = '${location['address'] ?? ''}, ${location['city'] ?? ''}'.trim();
    
    return PremiumListCard(
      title: location['name'] ?? 'Unknown',
      subtitle: address.isNotEmpty ? address : (location['phone'] ?? location['email'] ?? ''),
      trailing: isActive ? 'ACTIVE' : 'INACTIVE',
      leadingIcon: Icons.location_on_rounded,
      accentColor: NeonTheme.neonBlue,
      onTap: () => _showLocationDialog(location: location),
      padding: EdgeInsets.all(NeonTheme.spacing2XL),
      customTrailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            isActive ? 'ACTIVE' : 'INACTIVE',
            style: NeonTheme.bodySmall.copyWith(
              color: statusColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(width: NeonTheme.spacingSM),
          IconButton(
            icon: Icon(Icons.delete_rounded, color: NeonTheme.neonRed, size: 20),
            onPressed: () => _deleteLocation(location),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}

