import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import 'package:intl/intl.dart';

class BCNutritionAppointmentPage extends StatefulWidget {
  const BCNutritionAppointmentPage({super.key});

  @override
  State<BCNutritionAppointmentPage> createState() => _BCNutritionAppointmentPageState();
}

class _BCNutritionAppointmentPageState extends State<BCNutritionAppointmentPage> {
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _appointments = [];
  List<Map<String, dynamic>> _members = [];
  List<Map<String, dynamic>> _nutritionists = [];
  final _formKey = GlobalKey<FormState>();
  final _memberIdController = TextEditingController();
  final _notesController = TextEditingController();
  final _appointmentTimeController = TextEditingController();
  String _appointmentType = 'bc'; // bc, nutrition, both
  DateTime? _appointmentDate;
  String _nutritionistId = '';

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  @override
  void dispose() {
    _memberIdController.dispose();
    _notesController.dispose();
    _appointmentTimeController.dispose();
    super.dispose();
  }

  Future<void> _fetchData() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching BC & Nutrition appointments data...');
      
      // Fetch appointments - using nutritionist appointments
      final appointmentsResponse = await api.nutritionistApi.getAppointments();
      
      List<Map<String, dynamic>> appointmentsList = [];
      if (appointmentsResponse is List) {
        appointmentsList = List<Map<String, dynamic>>.from(appointmentsResponse.map((item) => item as Map<String, dynamic>));
      } else if (appointmentsResponse is Map) {
        final apptMap = appointmentsResponse as Map<String, dynamic>;
        final listData = apptMap['data'];
        if (listData is List) {
          appointmentsList = List<Map<String, dynamic>>.from(listData.map((item) => item as Map<String, dynamic>));
        }
      }

      // Fetch members
      final membersResponse = await api.membersApi.getAll(params: {'limit': '10000', 'page': '1'});
      List<Map<String, dynamic>> membersList = [];
      if (membersResponse is List) {
        membersList = List<Map<String, dynamic>>.from(membersResponse);
      }

      // Fetch nutritionists (from staff with nutritionist role)
      List<Map<String, dynamic>> nutritionistsList = [];
      try {
        final staffResponse = await api.staffApi.getAll();
        final List<dynamic> allStaff = staffResponse is List ? staffResponse : (staffResponse is Map ? ((staffResponse as Map)['data'] is List ? (staffResponse as Map)['data'] as List : []) : []);
        nutritionistsList = allStaff.where((staff) {
          if (staff is Map) {
            final role = (staff['role'] ?? '').toString().toLowerCase();
            return role == 'nutritionist';
          }
          return false;
        }).map((s) => s as Map<String, dynamic>).toList();
        // Fallback: if no nutritionists found, try member assignments endpoint
        if (nutritionistsList.isEmpty) {
          try {
            final nutritionistsResponse = await api.nutritionistApi.getMemberAssignments();
            if (nutritionistsResponse is List) {
              // Extract unique nutritionists from assignments
              final nutritionistIds = <String>{};
              for (var assignment in nutritionistsResponse) {
                if (assignment is Map && assignment['nutritionist_id'] != null) {
                  nutritionistIds.add(assignment['nutritionist_id'].toString());
                }
              }
              // Fetch staff details for these IDs (simplified - just use assignments)
              nutritionistsList = nutritionistsResponse.where((a) => a is Map && a['nutritionist'] != null).map((a) => a['nutritionist'] as Map<String, dynamic>).toList();
            }
          } catch (e2) {
            print('⚠️ Could not fetch nutritionists from member assignments: $e2');
          }
        }
      } catch (e) {
        print('⚠️ Could not fetch nutritionists: $e');
      }

      setState(() {
        _appointments = appointmentsList;
        _members = membersList;
        _nutritionists = nutritionistsList;
      });
      print('✅ Loaded ${appointmentsList.length} appointments, ${membersList.length} members, ${nutritionistsList.length} nutritionists');
    } catch (e) {
      print('❌ Error fetching data: $e');
      Get.snackbar('Error', 'Failed to fetch data: ${e.toString()}');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _createAppointment() async {
    if (!_formKey.currentState!.validate()) return;
    if (_appointmentDate == null) {
      Get.snackbar('Error', 'Please select appointment date');
      return;
    }

    try {
      await api.nutritionistApi.createAppointment({
        'member_id': _memberIdController.text,
        'appointment_type': _appointmentType,
        'appointment_date': _appointmentDate!.toIso8601String().split('T')[0],
        'appointment_time': _appointmentTimeController.text,
        'nutritionist_id': _nutritionistId.isNotEmpty ? _nutritionistId : null,
        'notes': _notesController.text,
      });
      Get.snackbar('Success', 'Appointment scheduled successfully!', backgroundColor: NeonTheme.neonGreen, colorText: Colors.white);
      setState(() {
        _showForm = false;
        _memberIdController.clear();
        _notesController.clear();
        _appointmentTimeController.clear();
        _appointmentDate = null;
        _nutritionistId = '';
      });
      _fetchData();
    } catch (e) {
      Get.snackbar('Error', 'Failed to schedule appointment: ${e.toString()}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final upcomingAppointments = _appointments.where((apt) {
      final date = apt['appointment_date'] != null
          ? DateTime.tryParse(apt['appointment_date'].toString())
          : null;
      return date != null && date.isAfter(DateTime.now());
    }).length;

    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => setState(() => _showForm = !_showForm),
        backgroundColor: NeonTheme.neonGreen,
        icon: Icon(_showForm ? Icons.close_rounded : Icons.add_rounded, color: Colors.black),
        label: Text(
          _showForm ? 'Close Form' : 'New Appointment',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
            : RefreshIndicator(
                onRefresh: _fetchData,
                color: NeonTheme.neonGreen,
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
                                Icons.calendar_today_rounded,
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
                                    'BC & NUTRITION APPOINTMENTS',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Schedule BC and nutrition sessions',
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
                    // Stats Card
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: PremiumStatCard(
                          title: 'Upcoming Appointments',
                          value: '$upcomingAppointments',
                          icon: Icons.calendar_today_rounded,
                          accentColor: NeonTheme.neonGreen,
                        ),
                      ),
                    ),
                    // Form
                    if (_showForm)
                      SliverToBoxAdapter(
                        child: Container(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                          child: PremiumCard(
                            padding: EdgeInsets.all(20.w),
                            borderRadius: 20.0,
                            accentColor: NeonTheme.neonGreen,
                            enableGlow: true,
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Schedule Appointment', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                              SizedBox(height: 20.h),
                              _buildFormField(
                                controller: _memberIdController,
                                label: 'Member ID *',
                                icon: Icons.person_rounded,
                                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                              ),
                              SizedBox(height: 16.h),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 12.w),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.95),
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                                child: DropdownButtonFormField<String>(
                                  value: _appointmentType,
                                  decoration: InputDecoration(
                                    labelText: 'Appointment Type',
                                    labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                    border: InputBorder.none,
                                    prefixIcon: Icon(Icons.category_rounded, color: NeonTheme.textSecondary),
                                  ),
                                  dropdownColor: Colors.white,
                                  style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                                  items: const [
                                    DropdownMenuItem(value: 'bc', child: Text('BC Only')),
                                    DropdownMenuItem(value: 'nutrition', child: Text('Nutrition Only')),
                                    DropdownMenuItem(value: 'both', child: Text('BC & Nutrition')),
                                  ],
                                  onChanged: (value) => setState(() => _appointmentType = value ?? 'bc'),
                                ),
                              ),
                              SizedBox(height: 16.h),
                              GestureDetector(
                                onTap: () async {
                                  final date = await showDatePicker(
                                    context: context,
                                    initialDate: DateTime.now().add(const Duration(days: 1)),
                                    firstDate: DateTime.now(),
                                    lastDate: DateTime.now().add(const Duration(days: 365)),
                                    builder: (context, child) {
                                      return Theme(
                                        data: Theme.of(context).copyWith(
                                          colorScheme: ColorScheme.dark(
                                            primary: NeonTheme.neonGreen,
                                            surface: NeonTheme.bgCard,
                                          ),
                                        ),
                                        child: child!,
                                      );
                                    },
                                  );
                                  if (date != null) {
                                    setState(() => _appointmentDate = date);
                                  }
                                },
                                child: Container(
                                  padding: EdgeInsets.all(16.w),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.95),
                                    borderRadius: BorderRadius.circular(16.r),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.calendar_today_rounded, color: NeonTheme.textSecondary),
                                      SizedBox(width: 12.w),
                                      Text(
                                        _appointmentDate != null
                                            ? DateFormat('yyyy-MM-dd').format(_appointmentDate!)
                                            : 'Select Appointment Date *',
                                        style: TextStyle(
                                          color: _appointmentDate != null ? NeonTheme.textPrimary : NeonTheme.textSecondary,
                                          fontSize: 15.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 16.h),
                              _buildFormField(
                                controller: _appointmentTimeController,
                                label: 'Appointment Time',
                                icon: Icons.access_time_rounded,
                                hintText: 'e.g., 10:00 AM',
                              ),
                              SizedBox(height: 16.h),
                              if (_nutritionists.isNotEmpty)
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.95),
                                    borderRadius: BorderRadius.circular(16.r),
                                  ),
                                  child: DropdownButtonFormField<String>(
                                    value: _nutritionistId.isNotEmpty ? _nutritionistId : null,
                                    decoration: InputDecoration(
                                      labelText: 'Nutritionist (Optional)',
                                      labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                      border: InputBorder.none,
                                      prefixIcon: Icon(Icons.person_outline_rounded, color: NeonTheme.textSecondary),
                                    ),
                                    dropdownColor: Colors.white,
                                    style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                                    items: [
                                      const DropdownMenuItem<String>(value: null, child: Text('None')),
                                      ..._nutritionists.map((n) => DropdownMenuItem(
                                            value: (n['id'] ?? n['_id'] ?? '').toString(),
                                            child: Text(n['name'] ?? 'Unknown'),
                                          )),
                                    ],
                                    onChanged: (value) => setState(() => _nutritionistId = value ?? ''),
                                  ),
                                ),
                              SizedBox(height: 16.h),
                              _buildFormField(
                                controller: _notesController,
                                label: 'Notes',
                                icon: Icons.note_rounded,
                                maxLines: 3,
                              ),
                              SizedBox(height: 20.h),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: _createAppointment,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: NeonTheme.neonGreen,
                                        foregroundColor: Colors.white,
                                        padding: EdgeInsets.symmetric(vertical: 14.h),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                                      ),
                                      child: Text('Schedule', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () => setState(() => _showForm = false),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: NeonTheme.bgCardLight,
                                        foregroundColor: Colors.white,
                                        padding: EdgeInsets.symmetric(vertical: 14.h),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                                      ),
                                      child: Text('Cancel', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                        ),
                      ),
                    // Section Header
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                        child: Text(
                          'Appointments',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    // Appointments List
                    _appointments.isEmpty
                        ? SliverToBoxAdapter(
                            child: Container(
                              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                              child: PremiumCard(
                                padding: EdgeInsets.all(40.w),
                                borderRadius: 20.0,
                                accentColor: NeonTheme.neonGreen,
                                child: Column(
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
                                return Padding(
                                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                  child: _buildAppointmentCard(_appointments[index]),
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

  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hintText,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: validator,
        style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
        decoration: InputDecoration(
          labelText: label,
          hintText: hintText,
          labelStyle: TextStyle(color: NeonTheme.textSecondary),
          hintStyle: TextStyle(color: NeonTheme.textSecondary),
          prefixIcon: Icon(icon, color: NeonTheme.textSecondary),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16.r),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white.withOpacity(0.95),
        ),
      ),
    );
  }

  Widget _buildAppointmentCard(Map<String, dynamic> appointment) {
    final memberName = appointment['member_name'] ?? appointment['member']?['name'] ?? 'Unknown Member';
    final memberId = appointment['member_id'] ?? 'N/A';
    final appointmentDate = appointment['appointment_date'] != null
        ? DateTime.tryParse(appointment['appointment_date'].toString())
        : null;
    final isUpcoming = appointmentDate != null && appointmentDate.isAfter(DateTime.now());
    final appointmentType = (appointment['appointment_type'] ?? 'bc').toString();
    final appointmentTime = appointment['appointment_time'] ?? '';
    final nutritionistName = appointment['nutritionist_name'] ?? appointment['nutritionist']?['name'] ?? '';

    // Get initials for avatar
    final initials = memberName.isNotEmpty
        ? memberName.split(' ').map((n) => n.isNotEmpty ? n[0].toUpperCase() : '').take(2).join()
        : '?';

    final typeColor = appointmentType == 'both' ? NeonTheme.neonPurple : NeonTheme.neonGreen;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isUpcoming ? typeColor.withOpacity(0.2) : NeonTheme.bgCardLight,
          width: 1,
        ),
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
                  color: typeColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(28.r),
                  border: Border.all(color: typeColor.withOpacity(0.3), width: 2),
                ),
                child: Icon(Icons.calendar_today_rounded, color: typeColor, size: 28.sp),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(memberName, style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                    SizedBox(height: 4.h),
                    Text('ID: $memberId', style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary)),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: isUpcoming ? typeColor.withOpacity(0.15) : NeonTheme.bgCardLight,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  isUpcoming ? 'Upcoming' : 'Past',
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                    color: isUpcoming ? typeColor : NeonTheme.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Container(height: 1, color: NeonTheme.bgCardLight),
          SizedBox(height: 16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Type', style: TextStyle(fontSize: 11.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600)),
                    SizedBox(height: 4.h),
                    Text(
                      appointmentType.toUpperCase(),
                      style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.white),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Date', style: TextStyle(fontSize: 11.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600)),
                    SizedBox(height: 4.h),
                    Text(
                      appointmentDate != null ? DateFormat('dd MMM yyyy').format(appointmentDate) : 'N/A',
                      style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (appointmentTime.toString().isNotEmpty) ...[
            SizedBox(height: 12.h),
            Row(
              children: [
                Icon(Icons.access_time_rounded, size: 14.sp, color: NeonTheme.textSecondary),
                SizedBox(width: 4.w),
                Text('Time: $appointmentTime', style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary)),
              ],
            ),
          ],
          if (nutritionistName.toString().isNotEmpty) ...[
            SizedBox(height: 8.h),
            Row(
              children: [
                Icon(Icons.person_rounded, size: 14.sp, color: NeonTheme.textSecondary),
                SizedBox(width: 4.w),
                Text('Nutritionist: $nutritionistName', style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
