import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/services/api_service.dart' as api;
import 'package:intl/intl.dart';

class NutritionistAppointmentsPage extends StatefulWidget {
  const NutritionistAppointmentsPage({super.key});

  @override
  State<NutritionistAppointmentsPage> createState() => _NutritionistAppointmentsPageState();
}

class _NutritionistAppointmentsPageState extends State<NutritionistAppointmentsPage> {
  List<Map<String, dynamic>> _appointments = [];
  List<Map<String, dynamic>> _members = [];
  bool _loading = true;
  String _activeTab = 'today';
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _loading = true);
    try {
      final [appointmentsRes, membersRes] = await Future.wait([
        api.nutritionistApi.getAppointments(params: {
          'date': DateFormat('yyyy-MM-dd').format(_selectedDate),
          if (_activeTab != 'all') 'status': _activeTab,
        }),
        api.membersApi.getAll(params: {'limit': '10000', 'page': '1'}).catchError((e) => []),
      ]);

      List<Map<String, dynamic>> appointmentsList = [];
      if (appointmentsRes is List) {
        appointmentsList = (appointmentsRes as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      } else if (appointmentsRes is Map) {
        final data = appointmentsRes['data'];
        if (data != null && data is List) {
          appointmentsList = (data as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }

      List<Map<String, dynamic>> membersList = [];
      if (membersRes is List) {
        membersList = (membersRes as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      } else if (membersRes is Map) {
        final data = membersRes['data'];
        if (data != null && data is List) {
          membersList = (data as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }

      setState(() {
        _appointments = appointmentsList;
        _members = membersList;
        _loading = false;
      });
    } catch (e) {
      print('❌ Error fetching appointments: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to load appointments. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      if (mounted) {
        setState(() {
          _appointments = [];
          _members = [];
          _loading = false;
        });
      }
    }
  }

  void _showAppointmentForm({Map<String, dynamic>? appointment}) {
    final memberIdController = TextEditingController(text: appointment?['member_id'] ?? '');
    final dateController = TextEditingController(text: appointment?['date'] ?? DateFormat('yyyy-MM-dd').format(DateTime.now()));
    final timeController = TextEditingController(text: appointment?['time'] ?? '');
    String selectedType = appointment?['type'] ?? 'consultation';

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
                appointment == null ? 'New Appointment' : 'Edit Appointment',
                style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              SizedBox(height: NeonTheme.spacing2XL),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: DropdownButtonFormField<String>(
                  value: selectedType,
                  style: TextStyle(color: Colors.black, fontSize: 15.sp),
                  decoration: InputDecoration(
                    labelText: 'Type',
                    labelStyle: TextStyle(color: NeonTheme.textSecondary),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.95),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16.r),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: ['consultation', 'diet_plan', 'progress_review']
                      .map((type) => DropdownMenuItem(
                            value: type,
                            child: Text(type.toUpperCase().replaceAll('_', ' '), style: TextStyle(color: Colors.black)),
                          ))
                      .toList(),
                  onChanged: (value) => setState(() => selectedType = value ?? 'consultation'),
                ),
              ),
              SizedBox(height: NeonTheme.spacingLG),
              GestureDetector(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(Duration(days: 365)),
                  );
                  if (picked != null) {
                    dateController.text = DateFormat('yyyy-MM-dd').format(picked);
                  }
                },
                child: AbsorbPointer(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: TextFormField(
                      controller: dateController,
                      style: TextStyle(color: Colors.black, fontSize: 15.sp),
                      decoration: InputDecoration(
                        labelText: 'Date',
                        labelStyle: TextStyle(color: NeonTheme.textSecondary),
                        prefixIcon: Icon(Icons.calendar_today_rounded, color: Colors.black54, size: 20.sp),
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
              ),
              SizedBox(height: NeonTheme.spacingLG),
              GestureDetector(
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.now(),
                  );
                  if (picked != null) {
                    timeController.text = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                  }
                },
                child: AbsorbPointer(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: TextFormField(
                      controller: timeController,
                      style: TextStyle(color: Colors.black, fontSize: 15.sp),
                      decoration: InputDecoration(
                        labelText: 'Time',
                        labelStyle: TextStyle(color: NeonTheme.textSecondary),
                        prefixIcon: Icon(Icons.access_time_rounded, color: Colors.black54, size: 20.sp),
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
              ),
              SizedBox(height: NeonTheme.spacing2XL),
              ElevatedButton(
                onPressed: () async {
                  try {
                    final payload = {
                      'member_id': memberIdController.text.trim(),
                      'date': dateController.text.trim(),
                      'time': timeController.text.trim(),
                      'type': selectedType,
                    };
                    if (appointment == null) {
                      await api.nutritionistApi.createAppointment(payload);
                    }
                    Get.snackbar('Success', 'Appointment ${appointment == null ? 'created' : 'updated'}');
                    Get.back();
                    _fetchData();
                  } catch (e) {
                    Get.snackbar('Error', 'Failed: ${e.toString()}');
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: NeonTheme.neonGreen,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: NeonTheme.spacingLG),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.save_rounded, size: 20.sp),
                    SizedBox(width: NeonTheme.spacingSM),
                    Text(
                      appointment == null ? 'Create' : 'Update',
                      style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return NeonTheme.neonGreen;
      case 'cancelled':
        return NeonTheme.neonRed;
      case 'scheduled':
      case 'upcoming':
        return NeonTheme.neonBlue;
      default:
        return NeonTheme.neonYellow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAppointmentForm(),
        backgroundColor: NeonTheme.neonGreen,
        icon: Icon(Icons.add_rounded, color: Colors.black),
        label: Text(
          'New Appointment',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
            : RefreshIndicator(
                onRefresh: _fetchData,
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
                                color: NeonTheme.neonBlue.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.calendar_today_rounded,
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
                                    'APPOINTMENTS',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage your appointments',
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
                              onPressed: _fetchData,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Tab Filter
                    SliverToBoxAdapter(
                      child: Container(
                        margin: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        decoration: BoxDecoration(
                          color: NeonTheme.bgCard,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Row(
                          children: ['today', 'upcoming', 'completed', 'all']
                              .map((tab) => Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() => _activeTab = tab);
                                        _fetchData();
                                      },
                                      child: Container(
                                        padding: EdgeInsets.symmetric(vertical: 14.h),
                                        decoration: BoxDecoration(
                                          gradient: _activeTab == tab
                                              ? LinearGradient(
                                                  colors: [NeonTheme.neonGreen, NeonTheme.neonBlue],
                                                )
                                              : null,
                                          borderRadius: BorderRadius.circular(12.r),
                                        ),
                                        child: Text(
                                          tab.toUpperCase(),
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: _activeTab == tab ? Colors.black : NeonTheme.textSecondary,
                                            fontWeight: _activeTab == tab ? FontWeight.bold : FontWeight.normal,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ))
                              .toList(),
                        ),
                      ),
                    ),
                    // Appointments List
                    _appointments.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: PremiumCard(
                                padding: EdgeInsets.all(40.w),
                                borderRadius: 20.0,
                                accentColor: NeonTheme.neonBlue,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.calendar_today_outlined, size: 80.sp, color: NeonTheme.textTertiary),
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
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final appointment = _appointments[index];
                                final memberName = appointment['member_name'] ??
                                    '${appointment['member']?['first_name'] ?? ''} ${appointment['member']?['last_name'] ?? ''}'.trim();
                                final status = (appointment['status'] ?? 'scheduled').toString().toLowerCase();
                                final statusColor = _getStatusColor(status);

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

                                String subtitle = (appointment['type'] ?? 'consultation').toString().replaceAll('_', ' ').toUpperCase();
                                final date = appointment['date'];
                                final time = appointment['time'] ?? appointment['start_time'];
                                if (date != null) {
                                  subtitle += '\n$date';
                                }
                                if (time != null) {
                                  subtitle += ' at $time';
                                }

                                return Padding(
                                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                  child: PremiumListCard(
                                    title: memberName.isEmpty ? 'Unknown' : memberName,
                                    subtitle: subtitle,
                                    trailing: status.toUpperCase(),
                                    leadingIcon: statusIcon,
                                    accentColor: statusColor,
                                    onTap: () => _showAppointmentForm(appointment: appointment),
                                    padding: EdgeInsets.all(20.w),
                                  ),
                                );
                              },
                              childCount: _appointments.length,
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
}
