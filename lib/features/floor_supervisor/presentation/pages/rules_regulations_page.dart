import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';

class RulesRegulationsPage extends StatefulWidget {
  const RulesRegulationsPage({super.key});

  @override
  State<RulesRegulationsPage> createState() => _RulesRegulationsPageState();
}

class _RulesRegulationsPageState extends State<RulesRegulationsPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _rules = [];
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _categoryController = TextEditingController();
  String _ruleType = 'general'; // general, warning, disciplinary

  @override
  void initState() {
    super.initState();
    _fetchRules();
  }

  Future<void> _fetchRules() async {
    setState(() => _loading = true);
    try {
      final response = await _apiService.get('/floor-supervisor/rules-regulations');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _rules = List<Map<String, dynamic>>.from(data['data'] ?? data ?? []);
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch rules');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _createRule() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final response = await _apiService.post(
        '/floor-supervisor/rules-regulations',
        body: {
          'title': _titleController.text,
          'description': _descriptionController.text,
          'category': _categoryController.text,
          'rule_type': _ruleType,
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Rule created successfully');
        setState(() {
          _showForm = false;
          _titleController.clear();
          _descriptionController.clear();
          _categoryController.clear();
        });
        _fetchRules();
      } else {
        Get.snackbar('Error', 'Failed to create rule');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to create rule');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Rules & Regulations',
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
                              'Add Rule',
                              style: AppTheme.titleLarge.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            GlassTextField(
                              label: 'Title *',
                              controller: _titleController,
                              hintText: 'Enter rule title',
                              prefixIcon: Icons.title,
                            ),
                            SizedBox(height: 16.h),
                            DropdownButtonFormField<String>(
                              value: _ruleType,
                              decoration: InputDecoration(
                                labelText: 'Rule Type',
                                prefixIcon: Icon(Icons.category),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              items: [
                                DropdownMenuItem(value: 'general', child: Text('General')),
                                DropdownMenuItem(value: 'warning', child: Text('Warning')),
                                DropdownMenuItem(value: 'disciplinary', child: Text('Disciplinary')),
                              ],
                              onChanged: (value) => setState(() => _ruleType = value ?? 'general'),
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Category',
                              controller: _categoryController,
                              hintText: 'Enter category',
                              prefixIcon: Icons.category,
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Description *',
                              controller: _descriptionController,
                              hintText: 'Enter rule description',
                              prefixIcon: Icons.description,
                              maxLines: 5,
                            ),
                            SizedBox(height: 20.h),
                            Row(
                              children: [
                                Expanded(
                                  child: GlassButton.primary(
                                    label: 'Create',
                                    onPressed: _createRule,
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

                  // Rules List
                  Text(
                    'Rules & Regulations',
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (_rules.isEmpty)
                    GlassCard.strong(
                      padding: EdgeInsets.all(40.w),
                      child: Column(
                        children: [
                          Icon(Icons.rule, size: 64.sp, color: AppTheme.mediumGray),
                          SizedBox(height: 16.h),
                          Text(
                            'No rules',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.darkGray,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._rules.map((rule) => _buildRuleCard(rule)),
                ],
              ),
            ),
    );
  }

  Widget _buildRuleCard(Map<String, dynamic> rule) {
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
                child: Icon(Icons.rule, color: AppTheme.primaryBlue, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rule['title'] ?? 'Unknown',
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    if (rule['category'] != null)
                      Text(
                        rule['category'],
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.darkGray,
                          fontSize: 12.sp,
                        ),
                      ),
                  ],
                ),
              ),
              GlassBadge(
                label: rule['rule_type'] ?? 'general',
                variant: rule['rule_type'] == 'disciplinary'
                    ? BadgeVariant.error
                    : rule['rule_type'] == 'warning'
                        ? BadgeVariant.warning
                        : BadgeVariant.info,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(),
          SizedBox(height: 12.h),
          Text(
            rule['description'] ?? '',
            style: AppTheme.bodyMedium.copyWith(
              fontSize: 14.sp,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    super.dispose();
  }
}

