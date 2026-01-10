import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/widgets/premium_card.dart';

class EmailSettingsPage extends StatefulWidget {
  const EmailSettingsPage({super.key});

  @override
  State<EmailSettingsPage> createState() => _EmailSettingsPageState();
}

class _EmailSettingsPageState extends State<EmailSettingsPage> {
  List<Map<String, dynamic>> _templates = [];
  bool _loading = true;
  bool _showForm = false;
  String? _editingId;

  final _nameController = TextEditingController();
  final _subjectController = TextEditingController();
  final _bodyController = TextEditingController();
  String _selectedType = 'welcome';

  @override
  void initState() {
    super.initState();
    _loadTemplates();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _subjectController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _loadTemplates() async {
    setState(() => _loading = true);
    try {
      // TODO: Add email templates API endpoint when available
      setState(() {
        _templates = [
          {'id': '1', 'name': 'Welcome Email', 'subject': 'Welcome to TheXL Gym', 'type': 'welcome', 'body': 'Welcome to our gym!'},
          {'id': '2', 'name': 'Payment Reminder', 'subject': 'Payment Due Reminder', 'type': 'payment_reminder', 'body': 'Your payment is due.'},
          {'id': '3', 'name': 'Membership Expiry', 'subject': 'Your Membership is Expiring', 'type': 'expiry', 'body': 'Your membership will expire soon.'},
        ];
        _loading = false;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to load templates: ${e.toString()}');
      setState(() => _loading = false);
    }
  }

  void _showTemplateForm({Map<String, dynamic>? template}) {
    _editingId = template?['id'];
    _nameController.text = template?['name'] ?? '';
    _subjectController.text = template?['subject'] ?? '';
    _bodyController.text = template?['body'] ?? '';
    _selectedType = template?['type'] ?? 'welcome';
    setState(() => _showForm = true);
  }

  Future<void> _saveTemplate() async {
    if (_nameController.text.isEmpty || _subjectController.text.isEmpty) {
      Get.snackbar('Error', 'Please fill all required fields');
      return;
    }

    try {
      // TODO: Add API call when endpoint is available
      Get.snackbar('Success', 'Template saved successfully');
      setState(() {
        _showForm = false;
        _editingId = null;
        _nameController.clear();
        _subjectController.clear();
        _bodyController.clear();
      });
      _loadTemplates();
    } catch (e) {
      Get.snackbar('Error', 'Failed to save: ${e.toString()}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (_showForm) {
            setState(() {
              _showForm = false;
              _editingId = null;
              _nameController.clear();
              _subjectController.clear();
              _bodyController.clear();
            });
          } else {
            _showTemplateForm();
          }
        },
        backgroundColor: NeonTheme.neonGreen,
        icon: Icon(_showForm ? Icons.close_rounded : Icons.add_rounded, color: Colors.black),
        label: Text(
          _showForm ? 'Close Form' : 'New Template',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonGreen),
                  strokeWidth: 3,
                ),
              )
            : _showForm
                ? CustomScrollView(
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
                                  Icons.email_rounded,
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
                                      'EMAIL TEMPLATES',
                                      style: NeonTheme.headlineSmall.copyWith(
                                        fontSize: 20.sp,
                                        fontWeight: FontWeight.w900,
                                        height: 1.2,
                                      ),
                                    ),
                                    SizedBox(height: 4.h),
                                    Text(
                                      _editingId == null ? 'Create new template' : 'Edit template',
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
                      // Form
                      SliverToBoxAdapter(
                        child: Container(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                          child: PremiumCard(
                            padding: EdgeInsets.all(20.w),
                            borderRadius: 20.0,
                            accentColor: NeonTheme.neonGreen,
                            enableGlow: true,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildFormField(
                                  controller: _nameController,
                                  hint: 'Template Name',
                                  icon: Icons.title_rounded,
                                ),
                                SizedBox(height: 16.h),
                                _buildFormField(
                                  controller: _subjectController,
                                  hint: 'Subject',
                                  icon: Icons.subject_rounded,
                                ),
                                SizedBox(height: 16.h),
                                _buildDropdown(
                                  value: _selectedType,
                                  hint: 'Type',
                                  items: ['welcome', 'payment_reminder', 'expiry', 'renewal'],
                                  onChanged: (value) => setState(() => _selectedType = value ?? 'welcome'),
                                ),
                                SizedBox(height: 16.h),
                                _buildFormField(
                                  controller: _bodyController,
                                  hint: 'Body',
                                  icon: Icons.message_rounded,
                                  maxLines: 8,
                                ),
                                SizedBox(height: 24.h),
                                ElevatedButton(
                                  onPressed: _saveTemplate,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: NeonTheme.neonGreen,
                                    foregroundColor: Colors.black,
                                    padding: EdgeInsets.symmetric(vertical: 16.h),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100.r)),
                                  ),
                                  child: Text(
                                    _editingId == null ? 'CREATE' : 'UPDATE',
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Bottom padding for FAB
                      SliverToBoxAdapter(child: SizedBox(height: 80.h)),
                    ],
                  )
                : RefreshIndicator(
                    onRefresh: _loadTemplates,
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
                                    color: NeonTheme.neonGreen.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  child: Icon(
                                    Icons.email_rounded,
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
                                        'EMAIL TEMPLATES',
                                        style: NeonTheme.headlineSmall.copyWith(
                                          fontSize: 20.sp,
                                          fontWeight: FontWeight.w900,
                                          height: 1.2,
                                        ),
                                      ),
                                      SizedBox(height: 4.h),
                                      Text(
                                        'Manage email templates',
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
                        // Templates List
                        _templates.isEmpty
                            ? SliverFillRemaining(
                                child: Center(
                                  child: Container(
                                    padding: EdgeInsets.all(40.w),
                                    child: PremiumCard(
                                      padding: EdgeInsets.all(40.w),
                                      borderRadius: 20.0,
                                      accentColor: NeonTheme.neonGreen,
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.email_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                          SizedBox(height: 20.h),
                                          Text(
                                            'No templates found',
                                            style: TextStyle(
                                              fontSize: 18.sp,
                                              fontWeight: FontWeight.w700,
                                              color: NeonTheme.textSecondary,
                                            ),
                                          ),
                                          SizedBox(height: 8.h),
                                          Text(
                                            'Pull down to refresh',
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              color: NeonTheme.textTertiary,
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
                                    return Padding(
                                      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                      child: _buildTemplateCard(_templates[index]),
                                    );
                                  },
                                  childCount: _templates.length,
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
    required String hint,
    required IconData icon,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: TextStyle(color: Colors.black, fontSize: 15.sp, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.black54, fontSize: 15.sp),
          prefixIcon: Icon(icon, color: Colors.black, size: 22.sp),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String value,
    required String hint,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.black54, fontSize: 15.sp),
          border: InputBorder.none,
        ),
        dropdownColor: Colors.white,
        style: TextStyle(color: Colors.black, fontSize: 15.sp, fontWeight: FontWeight.w500),
        items: items
            .map((item) => DropdownMenuItem(
                  value: item,
                  child: Text(item.replaceAll('_', ' ').toUpperCase()),
                ))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildTemplateCard(Map<String, dynamic> template) {
    return GestureDetector(
      onTap: () => _showTemplateForm(template: template),
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        padding: EdgeInsets.all(18.w),
        decoration: BoxDecoration(
          color: NeonTheme.bgCard,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: NeonTheme.neonBlue.withOpacity(0.2), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 50.w,
                  height: 50.w,
                  decoration: BoxDecoration(
                    color: NeonTheme.neonBlue.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Icon(Icons.email_rounded, color: NeonTheme.neonBlue, size: 24.sp),
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        template['name'] ?? 'Unknown',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: NeonTheme.neonPurple.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(100.r),
                          border: Border.all(color: NeonTheme.neonPurple.withOpacity(0.4), width: 1),
                        ),
                        child: Text(
                          (template['type'] ?? 'unknown').toString().toUpperCase().replaceAll('_', ' '),
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w800,
                            color: NeonTheme.neonPurple,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.delete_rounded, color: NeonTheme.neonRed, size: 22.sp),
                  onPressed: () {
                    Get.dialog(
                      AlertDialog(
                        backgroundColor: NeonTheme.bgCard,
                        title: Text(
                          'DELETE',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5),
                        ),
                        content: Text(
                          'Are you sure?',
                          style: TextStyle(color: NeonTheme.textSecondary),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Get.back(),
                            child: Text(
                              'CANCEL',
                              style: TextStyle(color: NeonTheme.textSecondary, fontWeight: FontWeight.w700),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Get.back();
                              Get.snackbar('Success', 'Template deleted');
                              _loadTemplates();
                            },
                            child: Text(
                              'DELETE',
                              style: TextStyle(color: NeonTheme.neonRed, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Text(
              'Subject: ${template['subject']}',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
                color: NeonTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

