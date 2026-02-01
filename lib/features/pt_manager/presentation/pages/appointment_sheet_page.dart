import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import 'package:intl/intl.dart';

class AppointmentSheetPage extends StatefulWidget {
  const AppointmentSheetPage({super.key});

  @override
  State<AppointmentSheetPage> createState() => _AppointmentSheetPageState();
}

class _AppointmentSheetPageState extends State<AppointmentSheetPage> {
  bool _loading = true;
  List<Map<String, dynamic>> _appointments = [];
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _fetchAppointments();
  }

  Future<void> _fetchAppointments() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching appointments for ${DateFormat('yyyy-MM-dd').format(_selectedDate)}...');
      final response = await api.ApiService().get(
        // NOTE: Backend does not implement /pt-manager/massage/appointments.
        // Use appointment slots as the closest available list.
        '/pt_manager/appointment_slots',
        queryParams: {
          // Backend expects date_filter
          'date_filter': DateFormat('yyyy-MM-dd').format(_selectedDate),
        },
      );
      final data = api.ApiService().handleResponse(response);
      print('✅ Appointments response: ${data.runtimeType}');
      
      List<Map<String, dynamic>> appointmentsList = [];
      if (data is List) {
        appointmentsList = List<Map<String, dynamic>>.from(data);
      } else if (data is Map) {
        final listData = data['data'];
        if (listData is List) {
          appointmentsList = List<Map<String, dynamic>>.from(listData);
        }
      }
      
      print('✅ Found ${appointmentsList.length} appointments');
      setState(() {
        _appointments = appointmentsList;
        _loading = false;
      });
    } catch (e) {
      print('❌ Error fetching appointments: $e');
      Get.snackbar('Error', 'Failed to fetch appointments: ${e.toString()}');
      setState(() => _loading = false);
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return NeonTheme.neonGreen;
      case 'cancelled':
        return NeonTheme.neonRed;
      default:
        return NeonTheme.neonBlue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonPink))
            : RefreshIndicator(
                onRefresh: _fetchAppointments,
                color: NeonTheme.neonPink,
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
                                color: NeonTheme.neonPink.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.calendar_today_rounded,
                                color: NeonTheme.neonPink,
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
                                    'APPOINTMENT SHEET',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    DateFormat('MMM dd, yyyy').format(_selectedDate),
                                    style: NeonTheme.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.calendar_today_rounded, color: NeonTheme.neonPink),
                              onPressed: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: _selectedDate,
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime(2025),
                                );
                                if (date != null) {
                                  setState(() => _selectedDate = date);
                                  _fetchAppointments();
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Appointments List
                    _appointments.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: Padding(
                                padding: EdgeInsets.all(40.w),
                                child: PremiumCard(
                                  padding: EdgeInsets.all(40.w),
                                  borderRadius: 20.0,
                                  accentColor: NeonTheme.neonPink,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.event_busy_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        'No appointments found',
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
                                final appointment = _appointments[index];
                                final memberName = appointment['member_name'] ?? 'Unknown';
                                final therapistName = appointment['therapist_name'] ?? 'Unknown';
                                final time = appointment['time'] ?? appointment['appointment_time'] ?? '';
                                final status = (appointment['status'] ?? 'scheduled').toString().toLowerCase();
                                final statusColor = _getStatusColor(status);
                                final subtitle = '$therapistName • $time';

                                IconData statusIcon = Icons.event_rounded;
                                switch (status) {
                                  case 'completed':
                                    statusIcon = Icons.check_circle_rounded;
                                    break;
                                  case 'cancelled':
                                    statusIcon = Icons.cancel_rounded;
                                    break;
                                  default:
                                    statusIcon = Icons.event_rounded;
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
                              childCount: _appointments.length,
                            ),
                          ),
                  ],
                ),
              ),
            ),
        ),
      ),
    );
  }
