import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

class PTTargetsPage extends StatefulWidget {
  const PTTargetsPage({super.key});

  @override
  State<PTTargetsPage> createState() => _PTTargetsPageState();
}

class _PTTargetsPageState extends State<PTTargetsPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _targets = [];
  List<Map<String, dynamic>> _trainers = [];
  String _activeTab = 'pt'; // pt, renewals
  final _formKey = GlobalKey<FormState>();
  final _trainerIdController = TextEditingController();
  final _targetValueController = TextEditingController();
  final _notesController = TextEditingController();
  String _targetType = 'pt';
  String _month = DateFormat('yyyy-MM').format(DateTime.now());

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _loading = true);
    try {
      final targetsResponse = await _apiService.get('/pt-manager/targets');
      final trainersResponse = await _apiService.get('/floor-supervisor/trainers');

      if (targetsResponse.statusCode == 200) {
        final data = json.decode(targetsResponse.body);
        setState(() {
          _targets = List<Map<String, dynamic>>.from(data['data'] ?? data ?? []);
        });
      }
      if (trainersResponse.statusCode == 200) {
        final data = json.decode(trainersResponse.body);
        setState(() {
          _trainers = List<Map<String, dynamic>>.from(data['data'] ?? data ?? []);
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch data');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _createTarget() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final response = await _apiService.post(
        '/pt-manager/targets',
        body: {
          'trainer_id': _trainerIdController.text,
          'target_type': _targetType,
          'target_value': _targetValueController.text,
          'month': _month,
          'notes': _notesController.text,
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Target created successfully');
        setState(() {
          _showForm = false;
          _trainerIdController.clear();
          _targetValueController.clear();
          _notesController.clear();
        });
        _fetchData();
      } else {
        Get.snackbar('Error', 'Failed to create target');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to create target');
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredTargets = _targets.where((t) => t['target_type'] == _activeTab).toList();

    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'PT Targets',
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
                  // Tabs
                  Row(
                    children: [
                      _buildTab('pt', 'Personal Training'),
                      SizedBox(width: 8.w),
                      _buildTab('renewals', 'Renewals'),
                    ],
                  ),
                  SizedBox(height: 24.h),

                  // Form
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
                              'Create Target',
                              style: AppTheme.titleLarge.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            DropdownButtonFormField<String>(
                              value: _trainerIdController.text.isNotEmpty ? _trainerIdController.text : null,
                              decoration: InputDecoration(
                                labelText: 'Trainer *',
                                prefixIcon: Icon(Icons.person),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              items: _trainers.map((t) => DropdownMenuItem(
                                value: t['id']?.toString() ?? t['_id']?.toString(),
                                child: Text(t['name'] ?? 'Unknown'),
                              )).toList(),
                              onChanged: (value) => setState(() => _trainerIdController.text = value ?? ''),
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Target Value *',
                              controller: _targetValueController,
                              hintText: 'Enter target value',
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.target,
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Month',
                              controller: TextEditingController(text: _month),
                              hintText: 'YYYY-MM',
                              prefixIcon: Icons.calendar_month,
                              onChanged: (value) => setState(() => _month = value),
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
                                    onPressed: _createTarget,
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

                  // Targets List
                  Text(
                    _activeTab == 'pt' ? 'Personal Training Targets' : 'Renewal Targets',
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (filteredTargets.isEmpty)
                    GlassCard.strong(
                      padding: EdgeInsets.all(40.w),
                      child: Column(
                        children: [
                          Icon(Icons.target, size: 64.sp, color: AppTheme.mediumGray),
                          SizedBox(height: 16.h),
                          Text(
                            'No targets',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.darkGray,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...filteredTargets.map((target) => _buildTargetCard(target)),
                ],
              ),
            ),
    );
  }

  Widget _buildTab(String tab, String label) {
    final isSelected = _activeTab == tab;
    return GestureDetector(
      onTap: () => setState(() => _activeTab = tab),
      child: GlassCard(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Text(
          label,
          style: AppTheme.labelLarge.copyWith(
            color: isSelected ? AppTheme.primaryBlue : AppTheme.darkGray,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            fontSize: 14.sp,
          ),
        ),
      ),
    );
  }

  Widget _buildTargetCard(Map<String, dynamic> target) {
    final trainer = _trainers.firstWhere(
      (t) => (t['id'] ?? t['_id']) == target['trainer_id'],
      orElse: () => {'name': 'Unknown'},
    );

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
                child: Icon(Icons.target, color: AppTheme.primaryBlue, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trainer['name'] ?? 'Unknown',
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Target: ${target['target_value'] ?? 'N/A'}',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.darkGray,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                target['month'] ?? 'N/A',
                style: AppTheme.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 14.sp,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _trainerIdController.dispose();
    _targetValueController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}

