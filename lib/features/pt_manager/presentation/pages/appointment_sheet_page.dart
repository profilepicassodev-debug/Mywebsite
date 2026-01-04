import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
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
        '/pt-manager/massage/appointments',
        queryParams: {
          'date': DateFormat('yyyy-MM-dd').format(_selectedDate),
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
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text('Appointment Sheet', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: _fetchAppointments,
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonBlue))
          : RefreshIndicator(
              onRefresh: _fetchAppointments,
              color: NeonTheme.neonBlue,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Date Selector Card
                    Container(
                      padding: EdgeInsets.all(16.w),
                      margin: EdgeInsets.only(bottom: 20.h),
                      decoration: BoxDecoration(
                        color: NeonTheme.bgCard,
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(color: NeonTheme.neonBlue.withOpacity(0.2), width: 1),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(12.w),
                            decoration: BoxDecoration(
                              color: NeonTheme.neonBlue.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Icon(Icons.calendar_today_rounded, size: 24.sp, color: NeonTheme.neonBlue),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: Text(
                              DateFormat('EEEE, MMMM dd, yyyy').format(_selectedDate),
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16.sp,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.chevron_left_rounded, color: Colors.white),
                            onPressed: () {
                              setState(() {
                                _selectedDate = _selectedDate.subtract(const Duration(days: 1));
                                _fetchAppointments();
                              });
                            },
                          ),
                          IconButton(
                            icon: Icon(Icons.chevron_right_rounded, color: Colors.white),
                            onPressed: () {
                              setState(() {
                                _selectedDate = _selectedDate.add(const Duration(days: 1));
                                _fetchAppointments();
                              });
                            },
                          ),
                          IconButton(
                            icon: Icon(Icons.today_rounded, color: Colors.white),
                            onPressed: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: _selectedDate,
                                firstDate: DateTime.now().subtract(const Duration(days: 365)),
                                lastDate: DateTime.now().add(const Duration(days: 365)),
                                builder: (context, child) {
                                  return Theme(
                                    data: Theme.of(context).copyWith(
                                      colorScheme: ColorScheme.dark(
                                        primary: NeonTheme.neonBlue,
                                        surface: NeonTheme.bgCard,
                                      ),
                                    ),
                                    child: child!,
                                  );
                                },
                              );
                              if (date != null) {
                                setState(() {
                                  _selectedDate = date;
                                  _fetchAppointments();
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    
                    // Stats Card
                    Container(
                      padding: EdgeInsets.all(20.w),
                      margin: EdgeInsets.only(bottom: 24.h),
                      decoration: BoxDecoration(
                        color: NeonTheme.bgCard,
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(color: NeonTheme.neonBlue.withOpacity(0.2), width: 1),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(12.w),
                            decoration: BoxDecoration(
                              color: NeonTheme.neonBlue.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Icon(Icons.event_rounded, color: NeonTheme.neonBlue, size: 28.sp),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Total Appointments',
                                  style: TextStyle(fontSize: 14.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  '${_appointments.length}',
                                  style: TextStyle(fontSize: 32.sp, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    Text('Appointments', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                    SizedBox(height: 12.h),
                    if (_appointments.isEmpty)
                      Container(
                        padding: EdgeInsets.all(40.w),
                        decoration: BoxDecoration(
                          color: NeonTheme.bgCard,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.event_busy_rounded, size: 64.sp, color: NeonTheme.textSecondary),
                            SizedBox(height: 16.h),
                            Text('No appointments', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600, color: NeonTheme.textSecondary)),
                          ],
                        ),
                      )
                    else
                      ...(_appointments.map((apt) => _buildAppointmentCard(apt)).toList()),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildAppointmentCard(Map<String, dynamic> appointment) {
    final memberName = appointment['member_name'] ?? 'Unknown Member';
    final therapistName = appointment['therapist_name'] ?? 'N/A';
    final status = (appointment['status'] ?? 'scheduled').toString().toLowerCase();
    final statusColor = _getStatusColor(status);
    final appointmentTime = appointment['appointment_time'] ?? appointment['time_slot'] ?? 'N/A';
    final appointmentType = appointment['appointment_type'] ?? appointment['type'] ?? 'N/A';

    // Get initials for avatar
    final initials = memberName.isNotEmpty
        ? memberName.split(' ').map((n) => n.isNotEmpty ? n[0].toUpperCase() : '').take(2).join()
        : '?';

    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: statusColor.withOpacity(0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56.w,
                height: 56.w,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [NeonTheme.neonBlue, NeonTheme.neonBlue.withOpacity(0.8)],
                  ),
                  borderRadius: BorderRadius.circular(28.r),
                  border: Border.all(color: NeonTheme.neonBlue.withOpacity(0.3), width: 2),
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(memberName, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16.sp, color: Colors.white)),
                    SizedBox(height: 4.h),
                    Text('Therapist: $therapistName', style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary)),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: statusColor),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Container(height: 1, color: NeonTheme.bgCardLight),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Time', style: TextStyle(fontSize: 11.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600)),
                    SizedBox(height: 4.h),
                    Text(appointmentTime, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.white)),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Type', style: TextStyle(fontSize: 11.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600)),
                    SizedBox(height: 4.h),
                    Text(appointmentType, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.white)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
