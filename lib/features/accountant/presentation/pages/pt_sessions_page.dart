import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class PTSessionsPage extends StatefulWidget {
  const PTSessionsPage({super.key});

  @override
  State<PTSessionsPage> createState() => _PTSessionsPageState();
}

class _PTSessionsPageState extends State<PTSessionsPage> {
  List<Map<String, dynamic>> _sessions = [];
  List<Map<String, dynamic>> _filteredSessions = [];
  bool _loading = true;
  String _searchQuery = '';
  String _statusFilter = 'all';

  @override
  void initState() {
    super.initState();
    _fetchSessions();
  }

  Future<void> _fetchSessions() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching PT sessions...');
      final response = await api.accountantApi.getPTSessions();
      print('✅ PT sessions response: ${response.runtimeType}');
      
      List<Map<String, dynamic>> sessionsList = [];
      if (response is List) {
        sessionsList = List<Map<String, dynamic>>.from(response.map((e) => e as Map<String, dynamic>));
      } else if (response is Map) {
        final data = (response as Map)['data'];
        if (data is List) {
          sessionsList = List<Map<String, dynamic>>.from(data.map((e) => e as Map<String, dynamic>));
        }
      }
      
      print('✅ Parsed ${sessionsList.length} PT sessions');
      setState(() {
        _sessions = sessionsList;
        _applyFilters();
        _loading = false;
      });
    } catch (e) {
      print('❌ Error fetching PT sessions: $e');
      Get.snackbar('Error', 'Failed to fetch PT sessions: ${e.toString()}');
      setState(() => _loading = false);
    }
  }

  void _applyFilters() {
    setState(() {
      _filteredSessions = _sessions.where((session) {
        if (_searchQuery.isNotEmpty) {
          final memberName = (session['member_name'] ?? session['member_id'] ?? '').toString().toLowerCase();
          final trainerName = (session['trainer_name'] ?? session['trainer_id'] ?? '').toString().toLowerCase();
          final searchLower = _searchQuery.toLowerCase();
          if (!memberName.contains(searchLower) && !trainerName.contains(searchLower)) {
            return false;
          }
        }

        if (_statusFilter != 'all') {
          final status = (session['status'] ?? 'completed').toString().toLowerCase();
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

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return NeonTheme.neonGreen;
      case 'pending':
        return NeonTheme.warning;
      case 'cancelled':
        return NeonTheme.error;
      default:
        return NeonTheme.textSecondary;
    }
  }

  void _viewSessionDetails(Map<String, dynamic> session) {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(20.w),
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
                    'PT Session Details',
                    style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: Colors.white),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
              SizedBox(height: 20.h),
              _buildDetailRow('Member', session['member_name'] ?? session['member_id'] ?? 'N/A'),
              _buildDetailRow('Trainer', session['trainer_name'] ?? session['trainer_id'] ?? 'N/A'),
              _buildDetailRow('Date', session['session_date'] ?? session['date'] ?? 'N/A'),
              _buildDetailRow('Time', session['session_time'] ?? session['time'] ?? 'N/A'),
              _buildDetailRow('Amount', '₹${session['amount'] ?? 0}'),
              _buildDetailRow('Status', (session['status'] ?? 'completed').toString().toUpperCase()),
              if (session['notes'] != null)
                _buildDetailRow('Notes', session['notes']),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100.w,
            child: Text(
              '$label:',
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: NeonTheme.textSecondary),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonPurple))
            : RefreshIndicator(
                onRefresh: _fetchSessions,
                color: NeonTheme.neonPurple,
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
                                Icons.fitness_center_rounded,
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
                                    'PT SESSIONS',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'View personal training sessions',
                                    style: NeonTheme.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                              decoration: BoxDecoration(
                                color: NeonTheme.neonPurple.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(color: NeonTheme.neonPurple.withOpacity(0.5)),
                              ),
                              child: Text(
                                '${_filteredSessions.length}',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.bold,
                                  color: NeonTheme.neonPurple,
                                ),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            IconButton(
                              icon: Icon(Icons.refresh_rounded, color: NeonTheme.neonPurple),
                              onPressed: _fetchSessions,
                              tooltip: 'Refresh',
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Search and Filter Section
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          decoration: BoxDecoration(
                            color: NeonTheme.bgCard,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: NeonTheme.bgCardLight),
                          ),
                          child: TextField(
                            onChanged: _onSearchChanged,
                            style: NeonTheme.bodyMedium,
                            decoration: InputDecoration(
                              hintText: 'Search by member or trainer...',
                              hintStyle: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                              prefixIcon: Icon(Icons.search_rounded, color: NeonTheme.neonBlue, size: 22.sp),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.95),
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: NeonTheme.bgCardLight),
                          ),
                          child: DropdownButton<String>(
                            value: _statusFilter,
                            isExpanded: true,
                            underline: const SizedBox(),
                            icon: Icon(Icons.filter_list_rounded, color: NeonTheme.neonBlue),
                            dropdownColor: Colors.white,
                            items: const [
                              DropdownMenuItem(value: 'all', child: Text('All Status')),
                              DropdownMenuItem(value: 'completed', child: Text('Completed')),
                              DropdownMenuItem(value: 'pending', child: Text('Pending')),
                              DropdownMenuItem(value: 'cancelled', child: Text('Cancelled')),
                            ],
                            onChanged: _onStatusFilterChanged,
                            style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                          ),
                        ),
                      ),
                    ),
                    // Sessions List
                    _filteredSessions.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: Padding(
                                padding: EdgeInsets.all(40.w),
                                child: PremiumCard(
                                  padding: EdgeInsets.all(40.w),
                                  borderRadius: 20.0,
                                  accentColor: NeonTheme.neonPurple,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.fitness_center_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        'No PT sessions found',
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
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                return Padding(
                                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                  child: _buildSessionCard(_filteredSessions[index]),
                                );
                              },
                              childCount: _filteredSessions.length,
                            ),
                          ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSessionCard(Map<String, dynamic> session) {
    final memberName = session['member_name'] ?? session['member_id'] ?? 'Unknown';
    final trainerName = session['trainer_name'] ?? session['trainer_id'] ?? 'Unknown';
    final date = session['session_date'] ?? session['date'] ?? 'N/A';
    final amount = session['amount'] ?? 0.0;
    final amountValue = amount is int ? amount.toDouble() : (amount is double ? amount : 0.0);
    final status = (session['status'] ?? 'completed').toString().toLowerCase();
    final statusColor = _getStatusColor(status);
    final subtitle = '$trainerName • $date';
    final trailing = '₹${amountValue.toStringAsFixed(0)}';

    return PremiumListCard(
      title: memberName.toString(),
      subtitle: subtitle,
      trailing: trailing,
      leadingIcon: Icons.fitness_center_rounded,
      accentColor: statusColor,
      padding: EdgeInsets.all(20.w),
      onTap: () => _viewSessionDetails(session),
      customTrailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            trailing,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: statusColor,
            ),
          ),
          SizedBox(height: 4.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(6.r),
            ),
            child: Text(
              status.toUpperCase(),
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.bold,
                color: statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
