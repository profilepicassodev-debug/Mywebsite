import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

class FollowUpCallsPage extends StatefulWidget {
  const FollowUpCallsPage({super.key});

  @override
  State<FollowUpCallsPage> createState() => _FollowUpCallsPageState();
}

class _FollowUpCallsPageState extends State<FollowUpCallsPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _followUps = [];
  final _formKey = GlobalKey<FormState>();
  final _memberIdController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _callDate;
  String _callTime = '';

  @override
  void initState() {
    super.initState();
    _fetchFollowUps();
  }

  Future<void> _fetchFollowUps() async {
    setState(() => _loading = true);
    try {
      // Backend: GET /nutrition/followups
      final response = await _apiService.get('/nutrition/followups');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _followUps = List<Map<String, dynamic>>.from(data['data'] ?? data ?? []);
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch follow-ups');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _createFollowUp() async {
    if (!_formKey.currentState!.validate()) return;
    if (_callDate == null) {
      Get.snackbar('Error', 'Please select call date');
      return;
    }

    try {
      // Backend: POST /nutrition/followups expects query params (member_id, notes)
      final note = 'Call ${_callDate!.toIso8601String().split('T')[0]} ${_callTime.isEmpty ? '' : _callTime} - ${_notesController.text}'.trim();
      final response = await _apiService.post(
        '/nutrition/followups',
        queryParams: {
          'member_id': _memberIdController.text,
          'notes': note,
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Follow-up scheduled');
        setState(() {
          _showForm = false;
          _memberIdController.clear();
          _notesController.clear();
          _callDate = null;
          _callTime = '';
        });
        _fetchFollowUps();
      } else {
        Get.snackbar('Error', 'Failed to schedule follow-up');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to schedule follow-up');
    }
  }

  @override
  Widget build(BuildContext context) {
    final pendingCalls = _followUps.where((f) => f['status'] != 'completed').length;

    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => setState(() => _showForm = !_showForm),
        backgroundColor: NeonTheme.neonGreen,
        icon: Icon(_showForm ? Icons.close_rounded : Icons.add_rounded, color: Colors.black),
        label: Text(
          _showForm ? 'Close Form' : 'Schedule Call',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
            : RefreshIndicator(
                onRefresh: _fetchFollowUps,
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
                                Icons.phone_callback_rounded,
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
                                    'FOLLOW-UP CALLS',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage follow-up calls',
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
                    // Stats
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: PremiumStatCard(
                          title: 'Pending Calls',
                          value: '$pendingCalls',
                          icon: Icons.pending_rounded,
                          accentColor: NeonTheme.neonYellow,
                        ),
                      ),
                    ),
                    // Form Section
                    if (_showForm)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                          child: PremiumCard(
                            padding: EdgeInsets.all(20.w),
                            borderRadius: 20.0,
                            accentColor: NeonTheme.neonBlue,
                            enableGlow: true,
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'Schedule Follow-up Call',
                                    style: TextStyle(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(height: 20.h),
                                  TextFormField(
                                    controller: _memberIdController,
                                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                    decoration: InputDecoration(
                                      labelText: 'Member ID *',
                                      hintText: 'Enter member ID',
                                      prefixIcon: Icon(Icons.person_rounded, size: 20.sp),
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12.r),
                                      ),
                                    ),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Please enter member ID';
                                      }
                                      return null;
                                    },
                                  ),
                                  SizedBox(height: 16.h),
                                  GestureDetector(
                                    onTap: () async {
                                      final date = await showDatePicker(
                                        context: context,
                                        initialDate: DateTime.now(),
                                        firstDate: DateTime.now(),
                                        lastDate: DateTime.now().add(Duration(days: 365)),
                                      );
                                      if (date != null) {
                                        setState(() => _callDate = date);
                                      }
                                    },
                                    child: TextFormField(
                                      controller: TextEditingController(
                                        text: _callDate != null
                                            ? DateFormat('yyyy-MM-dd').format(_callDate!)
                                            : '',
                                      ),
                                      style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                      enabled: false,
                                      decoration: InputDecoration(
                                        labelText: 'Call Date *',
                                        hintText: 'Select date',
                                        prefixIcon: Icon(Icons.calendar_today_rounded, size: 20.sp),
                                        filled: true,
                                        fillColor: Colors.white,
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12.r),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 16.h),
                                  TextFormField(
                                    controller: TextEditingController(text: _callTime),
                                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                    decoration: InputDecoration(
                                      labelText: 'Call Time',
                                      hintText: 'e.g., 10:00 AM',
                                      prefixIcon: Icon(Icons.access_time_rounded, size: 20.sp),
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12.r),
                                      ),
                                    ),
                                    onChanged: (value) => setState(() => _callTime = value),
                                  ),
                                  SizedBox(height: 16.h),
                                  TextFormField(
                                    controller: _notesController,
                                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                    maxLines: 3,
                                    decoration: InputDecoration(
                                      labelText: 'Notes',
                                      hintText: 'Additional notes',
                                      prefixIcon: Icon(Icons.note_rounded, size: 20.sp),
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12.r),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 20.h),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: _createFollowUp,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: NeonTheme.neonGreen,
                                            foregroundColor: Colors.black,
                                            padding: EdgeInsets.symmetric(vertical: 16.h),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12.r),
                                            ),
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
                                            padding: EdgeInsets.symmetric(vertical: 16.h),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12.r),
                                            ),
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
                    // Follow-ups List Section
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                        child: Text(
                          'FOLLOW-UP CALLS',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    // Follow-ups List
                    _followUps.isEmpty
                        ? SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                              child: PremiumCard(
                                padding: EdgeInsets.all(40.w),
                                borderRadius: 20.0,
                                accentColor: NeonTheme.neonBlue,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.phone_disabled, size: 80.sp, color: NeonTheme.textTertiary),
                                    SizedBox(height: 20.h),
                                    Text(
                                      'No follow-ups',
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
                                  child: _buildFollowUpCard(_followUps[index]),
                                );
                              },
                              childCount: _followUps.length,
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

  Widget _buildFollowUpCard(Map<String, dynamic> followUp) {
    final callDate = followUp['call_date'] != null
        ? DateTime.tryParse(followUp['call_date'].toString())
        : null;
    final status = followUp['status'] ?? 'pending';
    final statusColor = status == 'completed' ? NeonTheme.neonGreen : NeonTheme.neonYellow;
    final subtitle = callDate != null
        ? '${DateFormat('dd MMM yyyy').format(callDate)} • ${followUp['call_time'] ?? 'N/A'}'
        : '${followUp['call_time'] ?? 'N/A'}';

    return PremiumListCard(
      title: followUp['member_name'] ?? 'Unknown Member',
      subtitle: subtitle,
      trailing: status.toUpperCase(),
      leadingIcon: Icons.phone_callback_rounded,
      accentColor: statusColor,
      padding: EdgeInsets.all(20.w),
    );
  }

  @override
  void dispose() {
    _memberIdController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}

