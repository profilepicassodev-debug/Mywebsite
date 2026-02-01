import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

class MassageChecklistPage extends StatefulWidget {
  const MassageChecklistPage({super.key});

  @override
  State<MassageChecklistPage> createState() => _MassageChecklistPageState();
}

class _MassageChecklistPageState extends State<MassageChecklistPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  List<Map<String, dynamic>> _appointments = [];
  String? _selectedAppointmentId;
  Map<String, bool> _checklistItems = {
    'pre_massage_hygiene': false,
    'equipment_ready': false,
    'client_comfort': false,
    'post_massage_cleanup': false,
    'feedback_collected': false,
  };

  @override
  void initState() {
    super.initState();
    _fetchAppointments();
  }

  Future<void> _fetchAppointments() async {
    setState(() => _loading = true);
    try {
      // NOTE: Backend does not implement /pt-manager/massage/appointments.
      // Use appointment slots as the closest available list.
      final response = await _apiService.get(
        '/pt_manager/appointment_slots',
        queryParams: {
          // Backend expects date_filter, but mobile historically used date.
          'date_filter': DateFormat('yyyy-MM-dd').format(DateTime.now()),
        },
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _appointments = List<Map<String, dynamic>>.from(data['data'] ?? data ?? []);
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch appointments');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _updateChecklist() async {
    if (_selectedAppointmentId == null) return;

    try {
      // NOTE: Backend does not currently implement a checklist submit endpoint.
      // Keep the UI functional without crashing.
      Get.snackbar('Info', 'Checklist save is not available yet on backend');
    } catch (e) {
      Get.snackbar('Error', 'Failed to update checklist');
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedAppointment = _appointments.firstWhere(
      (apt) => (apt['id'] ?? apt['_id']) == _selectedAppointmentId,
      orElse: () => {},
    );

    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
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
                        Icons.checklist_rounded,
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
                            'MASSAGE CHECKLIST',
                            style: NeonTheme.headlineSmall.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w900,
                              height: 1.2,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Manage massage checklists',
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
            // Content will go here
            SliverToBoxAdapter(
              child: Container(
                padding: EdgeInsets.all(20.w),
                child: Text(
                  'Checklist content',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChecklistItem(String key, bool value) {
    final labels = {
      'pre_massage_hygiene': 'Pre-Massage Hygiene',
      'equipment_ready': 'Equipment Ready',
      'client_comfort': 'Client Comfort',
      'post_massage_cleanup': 'Post-Massage Cleanup',
      'feedback_collected': 'Feedback Collected',
    };

    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: GestureDetector(
        onTap: () {
          setState(() {
            _checklistItems[key] = !value;
          });
        },
        child: Row(
          children: [
            Container(
              width: 24.w,
              height: 24.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: value ? NeonTheme.neonGreen : NeonTheme.textTertiary,
                  width: 2,
                ),
                color: value ? NeonTheme.neonGreen : Colors.transparent,
              ),
              child: value
                  ? Icon(Icons.check, color: Colors.white, size: 16.sp)
                  : null,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                labels[key] ?? key,
                style: NeonTheme.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 14.sp,
                  decoration: value ? TextDecoration.lineThrough : null,
                  color: value ? NeonTheme.textTertiary : Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

