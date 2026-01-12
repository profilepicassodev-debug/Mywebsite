import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/utils/realtime_refresh_mixin.dart';

class EnquiriesPage extends StatefulWidget {
  const EnquiriesPage({super.key});

  @override
  State<EnquiriesPage> createState() => _EnquiriesPageState();
}

class _EnquiriesPageState extends State<EnquiriesPage> with RealtimeRefreshMixin {
  List<Map<String, dynamic>> _enquiries = [];
  List<Map<String, dynamic>> _filteredEnquiries = [];
  bool _loading = true;
  String _searchQuery = '';
  String _statusFilter = 'all'; // 'all', 'new', 'contacted', 'converted', 'lost'
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Start real-time auto-refresh (fetches immediately, then every 10 seconds)
    startAutoRefresh();
  }
  
  // Override fetchData from RealtimeRefreshMixin
  @override
  Future<void> fetchData() async {
    return _fetchEnquiries();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchEnquiries() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching enquiries...');
      final response = await api.enquiriesApi.getAll();
      print('✅ Enquiries response: ${response.runtimeType}');
      
      List<Map<String, dynamic>> enquiriesList = <Map<String, dynamic>>[];
      try {
        if (response is List) {
          enquiriesList = List<Map<String, dynamic>>.from(response);
        } else if (response is Map) {
          final data = (response as Map)['data'];
          if (data is List) {
            enquiriesList = List<Map<String, dynamic>>.from(data);
          }
        }
      } catch (e) {
        print('❌ Error parsing enquiries: $e');
      }
      print('✅ Parsed ${enquiriesList.length} enquiries');
      setState(() {
        _enquiries = enquiriesList;
        _applyFilters();
      });
    } catch (e) {
      print('❌ Error fetching enquiries: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to fetch enquiries. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      if (mounted) {
        setState(() {
          _enquiries = [];
          _filteredEnquiries = [];
        });
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _applyFilters() {
    setState(() {
      _filteredEnquiries = _enquiries.where((enquiry) {
        // Search filter
        if (_searchQuery.isNotEmpty) {
          final name = (enquiry['name'] ?? enquiry['first_name'] ?? '').toString().toLowerCase();
          final phone = (enquiry['phone'] ?? enquiry['phone_number'] ?? '').toString().toLowerCase();
          final email = (enquiry['email'] ?? '').toString().toLowerCase();
          final searchLower = _searchQuery.toLowerCase();
          if (!name.contains(searchLower) && !phone.contains(searchLower) && !email.contains(searchLower)) {
            return false;
          }
        }

        // Status filter
        if (_statusFilter != 'all') {
          final status = (enquiry['status'] ?? 'new').toString().toLowerCase();
          if (status != _statusFilter) {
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

  void _onStatusFilterChanged(String? value) {
    setState(() {
      _statusFilter = value ?? 'all';
    });
    _applyFilters();
  }

  void _viewEnquiryDetails(Map<String, dynamic> enquiry) {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(NeonTheme.spacingXL),
        decoration: BoxDecoration(
          color: NeonTheme.bgCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Enquiry Details',
                    style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: Colors.white),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
              SizedBox(height: NeonTheme.spacingXL),
              _buildDetailRow('Name', enquiry['name'] ?? enquiry['first_name'] ?? 'N/A'),
              _buildDetailRow('Phone', enquiry['phone'] ?? enquiry['phone_number'] ?? 'N/A'),
              _buildDetailRow('Email', enquiry['email'] ?? 'N/A'),
              _buildDetailRow('Status', (enquiry['status'] ?? 'new').toString().toUpperCase()),
              if (enquiry['source'] != null)
                _buildDetailRow('Source', enquiry['source'].toString()),
              if (enquiry['notes'] != null)
                _buildDetailRow('Notes', enquiry['notes'].toString()),
              if (enquiry['created_at'] != null)
                _buildDetailRow('Date', enquiry['created_at'].toString()),
              SizedBox(height: NeonTheme.spacingXL),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: NeonTheme.spacingSM),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100.w,
            child: Text(
              '$label:',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: NeonTheme.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 14.sp, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'converted':
        return NeonTheme.neonGreen;
      case 'new':
        return NeonTheme.neonBlue;
      case 'contacted':
        return NeonTheme.neonOrange;
      case 'lost':
        return NeonTheme.warning;
      default:
        return NeonTheme.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(AppRoutes.frontDeskOfficialEnquiry),
        backgroundColor: NeonTheme.neonBlue,
        icon: Icon(Icons.add_rounded, color: Colors.black),
        label: Text(
          'New Enquiry',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonBlue))
            : RefreshIndicator(
                onRefresh: _fetchEnquiries,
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
                                color: NeonTheme.neonBlue.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.help_outline_rounded,
                                color: NeonTheme.neonBlue,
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
                                    'ENQUIRIES',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage member enquiries',
                                    style: NeonTheme.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.refresh_rounded, color: NeonTheme.neonBlue),
                              onPressed: _fetchEnquiries,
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
                              hintText: 'Search by name, phone, or email...',
                              hintStyle: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                              prefixIcon: Icon(Icons.search, color: NeonTheme.neonBlue, size: 22.sp),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                            ),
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
                                  value: _statusFilter,
                                  isExpanded: true,
                                  underline: const SizedBox(),
                                  dropdownColor: NeonTheme.bgCard,
                                  style: NeonTheme.bodyMedium,
                                  icon: Icon(Icons.filter_list_rounded, color: NeonTheme.neonBlue),
                                  items: const [
                                    DropdownMenuItem(value: 'all', child: Text('All Status')),
                                    DropdownMenuItem(value: 'new', child: Text('New')),
                                    DropdownMenuItem(value: 'contacted', child: Text('Contacted')),
                                    DropdownMenuItem(value: 'converted', child: Text('Converted')),
                                    DropdownMenuItem(value: 'lost', child: Text('Lost')),
                                  ],
                                  onChanged: _onStatusFilterChanged,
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
                                '${_filteredEnquiries.length}',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                  color: NeonTheme.neonBlue,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Enquiries List
                    _filteredEnquiries.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: Container(
                                padding: EdgeInsets.all(40.w),
                                child: PremiumCard(
                                  padding: EdgeInsets.all(40.w),
                                  borderRadius: 20.0,
                                  accentColor: NeonTheme.neonRed,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.inbox_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        'No enquiries found',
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
                                  child: _buildEnquiryCard(_filteredEnquiries[index]),
                                );
                              },
                              childCount: _filteredEnquiries.length,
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

  Widget _buildEnquiryCard(Map<String, dynamic> enquiry) {
    final name = enquiry['name'] ?? enquiry['first_name'] ?? 'Unknown';
    final status = (enquiry['status'] ?? 'new').toString().toLowerCase();
    final statusColor = _getStatusColor(status);
    final phone = (enquiry['phone'] ?? enquiry['phone_number'] ?? '').toString();
    final email = (enquiry['email'] ?? '').toString();
    
    IconData statusIcon = Icons.new_releases_rounded;
    switch (status) {
      case 'contacted':
        statusIcon = Icons.phone_callback_rounded;
        break;
      case 'converted':
        statusIcon = Icons.check_circle_rounded;
        break;
      case 'lost':
        statusIcon = Icons.close_rounded;
        break;
      default:
        statusIcon = Icons.new_releases_rounded;
    }

    String subtitle = '';
    if (phone.isNotEmpty) {
      subtitle = phone;
    } else if (email.isNotEmpty) {
      subtitle = email;
    }
    
    return PremiumListCard(
      title: name,
      subtitle: subtitle,
      trailing: status.toUpperCase(),
      leadingIcon: statusIcon,
      accentColor: statusColor,
      onTap: () => _viewEnquiryDetails(enquiry),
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
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
