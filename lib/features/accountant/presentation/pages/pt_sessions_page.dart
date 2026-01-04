import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';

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
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text('PT Sessions', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: _fetchSessions,
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonPurple))
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    children: [
                      TextField(
                        onChanged: _onSearchChanged,
                        style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                        decoration: InputDecoration(
                          hintText: 'Search by member or trainer...',
                          hintStyle: TextStyle(color: NeonTheme.textSecondary.withOpacity(0.6)),
                          prefixIcon: Icon(Icons.search_rounded, color: NeonTheme.neonBlue, size: 22.sp),
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.95),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide.none),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide(color: NeonTheme.neonGreen, width: 2)),
                          contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.95),
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              child: DropdownButton<String>(
                                value: _statusFilter,
                                isExpanded: true,
                                underline: SizedBox(),
                                icon: Icon(Icons.filter_list_rounded, color: NeonTheme.neonBlue),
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
                          SizedBox(width: 12.w),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                            decoration: BoxDecoration(
                              color: NeonTheme.neonBlue.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: Text(
                              '${_filteredSessions.length} sessions',
                              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: NeonTheme.neonBlue),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _filteredSessions.isEmpty
                      ? Center(
                          child: Container(
                            padding: EdgeInsets.all(40.w),
                            decoration: BoxDecoration(
                              color: NeonTheme.bgCard,
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.fitness_center_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                                SizedBox(height: 16.h),
                                Text(
                                  'No PT sessions found',
                                  style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600, color: NeonTheme.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchSessions,
                          color: NeonTheme.neonPurple,
                          child: ListView.builder(
                            itemCount: _filteredSessions.length,
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            itemBuilder: (context, index) {
                              return _buildSessionCard(_filteredSessions[index]);
                            },
                          ),
                        ),
                ),
              ],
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

    return GestureDetector(
      onTap: () => _viewSessionDetails(session),
      child: Container(
        padding: EdgeInsets.all(16.w),
        margin: EdgeInsets.only(bottom: 12.h),
        decoration: BoxDecoration(
          color: NeonTheme.bgCard,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: statusColor.withOpacity(0.2), width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: 56.w,
              height: 56.w,
              decoration: BoxDecoration(
                color: NeonTheme.neonPurple.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(Icons.fitness_center_rounded, color: NeonTheme.neonPurple, size: 28.sp),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    memberName.toString(),
                    style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 6.h),
                  Row(
                    children: [
                      Icon(Icons.person_outline_rounded, size: 14.sp, color: NeonTheme.textSecondary),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: Text(
                          trainerName.toString(),
                          style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      Icon(Icons.calendar_today_rounded, size: 14.sp, color: NeonTheme.textSecondary),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: Text(
                          date.toString(),
                          style: TextStyle(fontSize: 12.sp, color: NeonTheme.textTertiary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '₹${amountValue.toStringAsFixed(0)}',
                  style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: NeonTheme.neonGreen),
                ),
                SizedBox(height: 8.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: statusColor),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
