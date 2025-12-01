import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';

class TransportationRoutesPage extends StatefulWidget {
  const TransportationRoutesPage({super.key});

  @override
  State<TransportationRoutesPage> createState() => _TransportationRoutesPageState();
}

class _TransportationRoutesPageState extends State<TransportationRoutesPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _routes = [];
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _startController = TextEditingController();
  final _endController = TextEditingController();
  final _distanceController = TextEditingController();
  final _durationController = TextEditingController();
  final _notesController = TextEditingController();
  String _status = 'active';

  @override
  void initState() {
    super.initState();
    _fetchRoutes();
  }

  Future<void> _fetchRoutes() async {
    setState(() => _loading = true);
    try {
      final response = await _apiService.get('/transportation/routes');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _routes = List<Map<String, dynamic>>.from(data['data'] ?? data ?? []);
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch routes');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _createRoute() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final response = await _apiService.post(
        '/transportation/routes',
        body: {
          'name': _nameController.text,
          'start': _startController.text,
          'end': _endController.text,
          'distance': _distanceController.text,
          'duration': _durationController.text,
          'status': _status,
          'notes': _notesController.text,
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Route created');
        setState(() {
          _showForm = false;
          _nameController.clear();
          _startController.clear();
          _endController.clear();
          _distanceController.clear();
          _durationController.clear();
          _notesController.clear();
        });
        _fetchRoutes();
      } else {
        Get.snackbar('Error', 'Failed to create route');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to create route');
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeRoutes = _routes.where((r) => r['status'] == 'active').length;

    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Transportation Routes',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.pureBlack),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: AppTheme.primaryBlue),
            onPressed: () => setState(() => _showForm = !_showForm),
          ),
        ],
      ),
      body: _loading
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StatCard(
                    title: 'Active Routes',
                    value: '$activeRoutes',
                    icon: Icons.directions_bus,
                    color: AppTheme.primaryBlue,
                  ),
                  SizedBox(height: 24.h),
                  if (_showForm)
                    GlassCard.strong(
                      padding: EdgeInsets.all(20.w),
                      margin: EdgeInsets.only(bottom: 16.h),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Add Route',
                              style: AppTheme.titleLarge.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            GlassTextField(
                              label: 'Route Name *',
                              controller: _nameController,
                              hintText: 'Enter route name',
                              prefixIcon: Icons.route,
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Start Location *',
                              controller: _startController,
                              hintText: 'Enter start location',
                              prefixIcon: Icons.location_on,
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'End Location *',
                              controller: _endController,
                              hintText: 'Enter end location',
                              prefixIcon: Icons.location_on,
                            ),
                            SizedBox(height: 16.h),
                            Row(
                              children: [
                                Expanded(
                                  child: GlassTextField(
                                    label: 'Distance (km)',
                                    controller: _distanceController,
                                    hintText: 'Enter distance',
                                    keyboardType: TextInputType.number,
                                    prefixIcon: Icons.straighten,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: GlassTextField(
                                    label: 'Duration (min)',
                                    controller: _durationController,
                                    hintText: 'Enter duration',
                                    keyboardType: TextInputType.number,
                                    prefixIcon: Icons.access_time,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 16.h),
                            DropdownButtonFormField<String>(
                              value: _status,
                              decoration: InputDecoration(
                                labelText: 'Status',
                                prefixIcon: Icon(Icons.check_circle),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              items: [
                                DropdownMenuItem(value: 'active', child: Text('Active')),
                                DropdownMenuItem(value: 'inactive', child: Text('Inactive')),
                              ],
                              onChanged: (value) => setState(() => _status = value ?? 'active'),
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Notes',
                              controller: _notesController,
                              hintText: 'Additional notes',
                              prefixIcon: Icons.note,
                              maxLines: 3,
                            ),
                            SizedBox(height: 20.h),
                            Row(
                              children: [
                                Expanded(
                                  child: GlassButton.primary(
                                    label: 'Create',
                                    onPressed: _createRoute,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: GlassButton.secondary(
                                    label: 'Cancel',
                                    onPressed: () => setState(() => _showForm = false),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  Text(
                    'Routes',
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (_routes.isEmpty)
                    GlassCard.strong(
                      padding: EdgeInsets.all(40.w),
                      child: Column(
                        children: [
                          Icon(Icons.directions_bus_outlined, size: 64.sp, color: AppTheme.mediumGray),
                          SizedBox(height: 16.h),
                          Text(
                            'No routes',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.darkGray,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._routes.map((route) => _buildRouteCard(route)),
                ],
        ),
      ),
    );
  }

  Widget _buildRouteCard(Map<String, dynamic> route) {
    return GlassCard.strong(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryBlue.withValues(alpha: 0.3),
                      AppTheme.primaryBlue.withValues(alpha: 0.1),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.directions_bus, color: AppTheme.primaryBlue, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      route['name'] ?? 'Unknown',
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '${route['start'] ?? 'N/A'} → ${route['end'] ?? 'N/A'}',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.darkGray,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              GlassBadge(
                label: route['status'] ?? 'active',
                variant: route['status'] == 'active'
                    ? BadgeVariant.success
                    : BadgeVariant.error,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (route['distance'] != null)
                _buildInfoItem('Distance', '${route['distance']} km'),
              if (route['duration'] != null)
                _buildInfoItem('Duration', '${route['duration']} min'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.labelSmall.copyWith(
            color: AppTheme.mediumGray,
            fontSize: 11.sp,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: AppTheme.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 13.sp,
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _startController.dispose();
    _endController.dispose();
    _distanceController.dispose();
    _durationController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}
