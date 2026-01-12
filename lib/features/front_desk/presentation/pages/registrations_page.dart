import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/routing/app_routes.dart';

class RegistrationsPage extends StatefulWidget {
  const RegistrationsPage({super.key});

  @override
  State<RegistrationsPage> createState() => _RegistrationsPageState();
}

class _RegistrationsPageState extends State<RegistrationsPage> {
  List<Map<String, dynamic>> _registrations = [];
  List<Map<String, dynamic>> _filteredRegistrations = [];
  bool _loading = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchRegistrations();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchRegistrations() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching registrations...');
      // Registrations are actually members - fetch from members API
      final response = await api.membersApi.getAll(params: {'limit': '10000', 'page': '1'});
      print('✅ Registrations response: ${response.runtimeType}');
      
      List<Map<String, dynamic>> registrationsList = [];
      if (response is List) {
        registrationsList = (response as List).map((item) {
          if (item is Map<String, dynamic>) {
            return item;
          }
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      } else if (response is Map) {
        final listData = response['data'];
        if (listData is List) {
          registrationsList = (listData as List).map((item) {
            if (item is Map<String, dynamic>) {
              return item;
            }
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }
      
      print('✅ Parsed ${registrationsList.length} registrations');
      setState(() {
        _registrations = registrationsList;
        _filteredRegistrations = registrationsList;
      });
    } catch (e) {
      print('❌ Error fetching registrations: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to fetch registrations. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      if (mounted) {
        setState(() {
          _registrations = [];
          _filteredRegistrations = [];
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
        _filteredRegistrations = _registrations;
      } else {
        _filteredRegistrations = _registrations.where((registration) {
          final name = (registration['name'] ?? '').toString().toLowerCase();
          final email = (registration['email'] ?? '').toString().toLowerCase();
          final phone = (registration['phone'] ?? '').toString().toLowerCase();
          final status = (registration['status'] ?? '').toString().toLowerCase();
          final searchLower = query.toLowerCase();
          return name.contains(searchLower) || email.contains(searchLower) || phone.contains(searchLower) || status.contains(searchLower);
        }).toList();
      }
    });
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return NeonTheme.neonGreen;
      case 'rejected':
        return NeonTheme.warning;
      case 'pending':
        return NeonTheme.neonOrange;
      default:
        return NeonTheme.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(AppRoutes.adminMembers),
        backgroundColor: NeonTheme.neonGreen,
        icon: Icon(Icons.add_rounded, color: Colors.black),
        label: Text(
          'New Registration',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonBlue))
            : RefreshIndicator(
                onRefresh: _fetchRegistrations,
                color: NeonTheme.neonBlue,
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
                                Icons.person_add_rounded,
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
                                    'REGISTRATIONS',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage member registrations',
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
                            controller: _searchController,
                            onChanged: _onSearchChanged,
                            style: NeonTheme.bodyMedium,
                            decoration: InputDecoration(
                              hintText: 'Search registrations...',
                              hintStyle: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                              prefixIcon: Icon(Icons.search, color: NeonTheme.neonBlue, size: 22.sp),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Registrations List
                    _filteredRegistrations.isEmpty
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
                                      Icon(Icons.person_off_rounded, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        'No registrations found',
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
                              ),
                            ),
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                return Padding(
                                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                  child: _buildRegistrationCard(_filteredRegistrations[index]),
                                );
                              },
                              childCount: _filteredRegistrations.length,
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

  Widget _buildRegistrationCard(Map<String, dynamic> registration) {
    final name = registration['name'] ??
        '${registration['first_name'] ?? ''} ${registration['last_name'] ?? ''}'.trim();
    final status = (registration['status'] ?? 'pending').toString().toLowerCase();
    final statusColor = _getStatusColor(status);
    final subtitle = registration['email'] ?? registration['phone'] ?? '';
    
    return PremiumListCard(
      title: name.isNotEmpty ? name : 'Unknown',
      subtitle: subtitle,
      trailing: status.toUpperCase(),
      leadingIcon: Icons.person_rounded,
      accentColor: statusColor,
      onTap: () {
        Get.toNamed(AppRoutes.adminMembers);
      },
      padding: EdgeInsets.all(20.w),
      customTrailing: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: statusColor.withOpacity(0.15),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Text(
          status.toUpperCase(),
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w700,
            color: statusColor,
          ),
        ),
      ),
    );
  }
}
