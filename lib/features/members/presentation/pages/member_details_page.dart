import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/routing/app_routes.dart';
import 'package:intl/intl.dart';

class MemberDetailsPage extends StatefulWidget {
  final String memberId;
  
  const MemberDetailsPage({super.key, required this.memberId});

  @override
  State<MemberDetailsPage> createState() => _MemberDetailsPageState();
}

class _MemberDetailsPageState extends State<MemberDetailsPage> {
  Map<String, dynamic>? _member;
  List<Map<String, dynamic>> _inbodyMeasurements = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchMemberDetails();
  }

  Future<void> _fetchMemberDetails() async {
    setState(() => _loading = true);
    try {
      final [memberRes, measurementsRes] = await Future.wait([
        api.membersApi.getById(widget.memberId),
        api.inBodyApi.getMeasurements(params: {'member_id': widget.memberId}).catchError((e) => []),
      ]);

      setState(() {
        _member = memberRes is Map ? Map<String, dynamic>.from(memberRes) : null;
        _inbodyMeasurements = measurementsRes is List ? List<Map<String, dynamic>>.from(measurementsRes) : [];
        _loading = false;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to load member details: ${e.toString()}');
      setState(() => _loading = false);
    }
  }

  String _getMemberName() {
    if (_member == null) return 'Unknown';
    final firstName = _member!['first_name'] ?? _member!['firstName'] ?? '';
    final lastName = _member!['last_name'] ?? _member!['lastName'] ?? '';
    final name = _member!['name'] ?? '';
    return '${firstName} ${lastName}'.trim().isEmpty ? name : '${firstName} ${lastName}'.trim();
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text('Member Details', style: AppTheme.headlineSmall),
        actions: [
          IconButton(icon: Icon(Icons.edit), onPressed: () {}),
          IconButton(icon: Icon(Icons.refresh), onPressed: _fetchMemberDetails),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : _member == null
              ? Center(child: Text('Member not found', style: AppTheme.bodyLarge))
              : RefreshIndicator(
                  onRefresh: _fetchMemberDetails,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GlassCard.strong(
                          child: Column(
                            children: [
                              Container(
                                width: 80.w,
                                height: 80.w,
                                decoration: BoxDecoration(
                                  gradient: AppTheme.primaryGradient,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.person, color: AppTheme.pureWhite, size: 40.sp),
                              ),
                              SizedBox(height: 16.h),
                              Text(_getMemberName(), style: AppTheme.headlineSmall.copyWith(fontWeight: FontWeight.bold)),
                              SizedBox(height: 8.h),
                              GlassBadge(
                                label: (_member!['status'] ?? _member!['membership_status'] ?? 'active').toString().toUpperCase(),
                                variant: _member!['status'] == 'active' ? BadgeVariant.success : BadgeVariant.error,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 16.h),
                        GlassCard.strong(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Contact Information', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.bold)),
                              SizedBox(height: 16.h),
                              _buildInfoRow(Icons.email, 'Email', _member!['email'] ?? 'N/A'),
                              SizedBox(height: 12.h),
                              _buildInfoRow(Icons.phone, 'Phone', _member!['phone'] ?? _member!['phone_number'] ?? 'N/A'),
                              if (_member!['address'] != null) ...[
                                SizedBox(height: 12.h),
                                _buildInfoRow(Icons.location_on, 'Address', _member!['address']),
                              ],
                            ],
                          ),
                        ),
                        SizedBox(height: 16.h),
                        GlassCard.strong(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Membership Information', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.bold)),
                              SizedBox(height: 16.h),
                              _buildInfoRow(Icons.card_membership, 'Plan', _member!['membership_type'] ?? _member!['plan_name'] ?? 'N/A'),
                              if (_member!['join_date'] != null || _member!['joinDate'] != null) ...[
                                SizedBox(height: 12.h),
                                _buildInfoRow(
                                  Icons.calendar_today,
                                  'Join Date',
                                  DateFormat('MMM dd, yyyy').format(DateTime.parse(_member!['join_date'] ?? _member!['joinDate'])),
                                ),
                              ],
                              if (_member!['membership_expiry'] != null || _member!['end_date'] != null) ...[
                                SizedBox(height: 12.h),
                                _buildInfoRow(
                                  Icons.event,
                                  'Expiry Date',
                                  DateFormat('MMM dd, yyyy').format(DateTime.parse(_member!['membership_expiry'] ?? _member!['end_date'])),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (_inbodyMeasurements.isNotEmpty) ...[
                          SizedBox(height: 16.h),
                          GlassCard.strong(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text('InBody Measurements', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.bold)),
                                    ),
                                    TextButton(
                                      onPressed: () => Get.toNamed(AppRoutes.adminInBody),
                                      child: Text('View All'),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 16.h),
                                ..._inbodyMeasurements.take(5).map((measurement) => Padding(
                                      padding: EdgeInsets.only(bottom: 12.h),
                                      child: GlassCard(
                                        child: Row(
                                          children: [
                                            Icon(Icons.monitor_weight, color: AppTheme.primaryBlue, size: 24.sp),
                                            SizedBox(width: 12.w),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    DateFormat('MMM dd, yyyy HH:mm').format(DateTime.parse(measurement['created_at'] ?? measurement['measurement_date'])),
                                                    style: AppTheme.titleMedium,
                                                  ),
                                                  if (measurement['weight'] != null)
                                                    Text('Weight: ${measurement['weight']} kg', style: AppTheme.bodySmall),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    )),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primaryBlue, size: 20.sp),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTheme.labelSmall.copyWith(color: AppTheme.darkGray)),
              SizedBox(height: 4.h),
              Text(value, style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    );
  }
}
