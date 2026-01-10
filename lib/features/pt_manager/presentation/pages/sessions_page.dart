import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/services/api_service.dart' as api;
import 'package:intl/intl.dart';

class PTManagerSessionsPage extends StatefulWidget {
  const PTManagerSessionsPage({super.key});

  @override
  State<PTManagerSessionsPage> createState() => _PTManagerSessionsPageState();
}

class _PTManagerSessionsPageState extends State<PTManagerSessionsPage> {
  List<Map<String, dynamic>> _sessions = [];
  bool _loading = true;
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
      final response = await api.ptManagerApi.getSessions(params: {
        if (_statusFilter != 'all') 'status': _statusFilter,
      });
      
      print('✅ PT sessions response: ${response.runtimeType}');
      List<Map<String, dynamic>> sessionsList = [];
      if (response is List) {
        sessionsList = List<Map<String, dynamic>>.from(response);
      } else {
        try {
          final mapResponse = response as Map;
          final data = mapResponse['data'];
          if (data != null && data is List) {
            sessionsList = List<Map<String, dynamic>>.from((data as List).map((e) => e as Map<String, dynamic>));
          }
        } catch (e) {
          sessionsList = [];
        }
      }
      
      print('✅ Found ${sessionsList.length} sessions');
      setState(() {
        _sessions = sessionsList;
        _loading = false;
      });
    } catch (e) {
      print('❌ Error fetching sessions: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to load sessions. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      if (mounted) {
        setState(() {
          _sessions = [];
          _loading = false;
        });
      }
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return NeonTheme.neonGreen;
      case 'confirmed':
        return NeonTheme.neonBlue;
      case 'cancelled':
        return NeonTheme.neonRed;
      default:
        return NeonTheme.neonYellow;
    }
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
                                    'View and manage PT sessions',
                                    style: NeonTheme.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.refresh_rounded, color: NeonTheme.neonPurple),
                              onPressed: _fetchSessions,
                              tooltip: 'Refresh',
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Filter Section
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
                          child: DropdownButtonFormField<String>(
                            value: _statusFilter,
                            decoration: InputDecoration(
                              labelText: 'Filter by Status',
                              labelStyle: TextStyle(color: NeonTheme.textSecondary),
                              border: InputBorder.none,
                              prefixIcon: Icon(Icons.filter_list_rounded, color: NeonTheme.textSecondary),
                            ),
                            dropdownColor: Colors.white,
                            style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                            items: ['all', 'scheduled', 'confirmed', 'completed', 'cancelled']
                                .map((status) => DropdownMenuItem(
                                      value: status,
                                      child: Text(status.toUpperCase()),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              setState(() => _statusFilter = value ?? 'all');
                              _fetchSessions();
                            },
                          ),
                        ),
                      ),
                    ),
                    // Sessions List
                    _sessions.isEmpty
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
                                        'No sessions found',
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
                                final session = _sessions[index];
                                final memberName = session['member_name'] ?? session['member']?['name'] ?? 'Unknown';
                                final trainerName = session['trainer_name'] ?? session['trainer']?['name'] ?? 'Unknown';
                                final status = (session['status'] ?? 'scheduled').toString().toLowerCase();
                                final statusColor = _getStatusColor(status);
                                final startTime = session['start_time'];

                                IconData statusIcon = Icons.event_rounded;
                                switch (status) {
                                  case 'completed':
                                    statusIcon = Icons.check_circle_rounded;
                                    break;
                                  case 'cancelled':
                                    statusIcon = Icons.close_rounded;
                                    break;
                                  case 'confirmed':
                                    statusIcon = Icons.event_available_rounded;
                                    break;
                                  default:
                                    statusIcon = Icons.event_rounded;
                                }

                                String subtitle = 'Trainer: $trainerName';
                                if (startTime != null) {
                                  subtitle += ' • ${DateFormat('MMM dd, yyyy HH:mm').format(DateTime.parse(startTime.toString()))}';
                                }

                                return Padding(
                                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                  child: PremiumListCard(
                                    title: memberName,
                                    subtitle: subtitle,
                                    trailing: status.toUpperCase(),
                                    leadingIcon: statusIcon,
                                    accentColor: statusColor,
                                    padding: EdgeInsets.all(20.w),
                                  ),
                                );
                              },
                              childCount: _sessions.length,
                            ),
                          ),
                  ],
                ),
              ),
            ),
    );
  }
}
