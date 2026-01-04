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
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text('Enquiries', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: _fetchEnquiries,
          ),
          IconButton(
            icon: Icon(Icons.add_rounded, color: Colors.white),
            onPressed: () => Get.toNamed(AppRoutes.frontDeskOfficialEnquiry),
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonBlue))
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(NeonTheme.spacingLG),
                  child: Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: TextField(
                          controller: _searchController,
                          style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                          decoration: InputDecoration(
                            hintText: 'Search by name, phone, or email...',
                            hintStyle: TextStyle(color: NeonTheme.textSecondary),
                            prefixIcon: Icon(Icons.search_rounded, color: NeonTheme.textSecondary),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16.r),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.95),
                          ),
                          onChanged: _onSearchChanged,
                        ),
                      ),
                      SizedBox(height: NeonTheme.spacingMD),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingMD),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.95),
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              child: DropdownButton<String>(
                                value: _statusFilter,
                                isExpanded: true,
                                underline: const SizedBox(),
                                dropdownColor: Colors.white,
                                style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                                icon: Icon(Icons.filter_list_rounded, color: NeonTheme.textSecondary),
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
                          SizedBox(width: NeonTheme.spacingMD),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG, vertical: NeonTheme.spacingMD),
                            decoration: BoxDecoration(
                              color: NeonTheme.neonBlue.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12.r),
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
                    ],
                  ),
                ),
                Expanded(
                  child: _filteredEnquiries.isEmpty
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
                                Icon(Icons.inbox_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                                SizedBox(height: NeonTheme.spacingLG),
                                Text(
                                  'No enquiries found',
                                  style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600, color: NeonTheme.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchEnquiries,
                          color: NeonTheme.neonBlue,
                          child: ListView.builder(
                            itemCount: _filteredEnquiries.length,
                            padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG),
                            itemBuilder: (context, index) {
                              return _buildEnquiryCard(_filteredEnquiries[index]);
                            },
                          ),
                        ),
                ),
              ],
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

    return Padding(
      padding: EdgeInsets.only(bottom: NeonTheme.spacingMD),
      child: PremiumListCard(
        title: name,
        subtitle: subtitle,
        trailing: status.toUpperCase(),
        leadingIcon: statusIcon,
        accentColor: statusColor,
        onTap: () => _viewEnquiryDetails(enquiry),
        padding: EdgeInsets.all(NeonTheme.spacingLG),
      ),
    );
  }
}
