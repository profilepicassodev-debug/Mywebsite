import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

class NoticeToStaffPage extends StatefulWidget {
  const NoticeToStaffPage({super.key});

  @override
  State<NoticeToStaffPage> createState() => _NoticeToStaffPageState();
}

class _NoticeToStaffPageState extends State<NoticeToStaffPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _notices = [];
  List<Map<String, dynamic>> _staff = [];
  String _documentType = 'notice'; // notice, warning, termination
  final _formKey = GlobalKey<FormState>();
  final _staffIdController = TextEditingController();
  final _subjectController = TextEditingController();
  final _contentController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _issueDate;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _loading = true);
    try {
      final noticesResponse = await _apiService.get('/hrm/notices');
      final staffResponse = await _apiService.get('/staff');

      if (noticesResponse.statusCode == 200) {
        final data = json.decode(noticesResponse.body);
        setState(() {
          _notices = List<Map<String, dynamic>>.from(data['data'] ?? data ?? []);
        });
      }
      if (staffResponse.statusCode == 200) {
        final data = json.decode(staffResponse.body);
        setState(() {
          _staff = List<Map<String, dynamic>>.from(data['data'] ?? data ?? []);
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch data');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _createNotice() async {
    if (!_formKey.currentState!.validate()) return;
    if (_issueDate == null) {
      Get.snackbar('Error', 'Please select issue date');
      return;
    }

    try {
      final endpoint = _documentType == 'notice'
          ? '/hrm/notices'
          : _documentType == 'warning'
              ? '/hrm/warning-letters'
              : '/hrm/termination-letters';

      final response = await _apiService.post(
        endpoint,
        body: {
          'staff_id': _staffIdController.text,
          'subject': _subjectController.text,
          'content': _contentController.text,
          'issue_date': _issueDate!.toIso8601String().split('T')[0],
          'notes': _notesController.text,
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Document created');
        setState(() {
          _showForm = false;
          _staffIdController.clear();
          _subjectController.clear();
          _contentController.clear();
          _notesController.clear();
          _issueDate = null;
        });
        _fetchData();
      } else {
        Get.snackbar('Error', 'Failed to create document');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to create document');
    }
  }

  Future<void> _downloadDocument(String documentId, String type) async {
    try {
      final response = await _apiService.get('/hrm/notices/$documentId/download');
      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Document downloaded');
      } else {
        Get.snackbar('Error', 'Failed to download document');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to download document');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Notice to Staff',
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
                  Row(
                    children: [
                      _buildDocTypeTab('notice', 'Notices'),
                      SizedBox(width: 8.w),
                      _buildDocTypeTab('warning', 'Warnings'),
                      SizedBox(width: 8.w),
                      _buildDocTypeTab('termination', 'Terminations'),
                    ],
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
                              'Create ${_documentType == 'notice' ? 'Notice' : _documentType == 'warning' ? 'Warning Letter' : 'Termination Letter'}',
                              style: AppTheme.titleLarge.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            DropdownButtonFormField<String>(
                              value: _staffIdController.text.isNotEmpty ? _staffIdController.text : null,
                              decoration: InputDecoration(
                                labelText: 'Staff *',
                                prefixIcon: Icon(Icons.person),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              items: _staff.map((s) => DropdownMenuItem(
                                value: s['id']?.toString() ?? s['_id']?.toString(),
                                child: Text(s['name'] ?? 'Unknown'),
                              )).toList(),
                              onChanged: (value) => setState(() => _staffIdController.text = value ?? ''),
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Subject *',
                              controller: _subjectController,
                              hintText: 'Enter subject',
                              prefixIcon: Icons.subject,
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Content *',
                              controller: _contentController,
                              hintText: 'Enter content',
                              prefixIcon: Icons.description,
                              maxLines: 5,
                            ),
                            SizedBox(height: 16.h),
                            GestureDetector(
                              onTap: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime.now().subtract(Duration(days: 365)),
                                  lastDate: DateTime.now(),
                                );
                                if (date != null) {
                                  setState(() => _issueDate = date);
                                }
                              },
                              child: GlassTextField(
                                label: 'Issue Date *',
                                controller: TextEditingController(
                                  text: _issueDate != null
                                      ? DateFormat('yyyy-MM-dd').format(_issueDate!)
                                      : '',
                                ),
                                hintText: 'Select date',
                                prefixIcon: Icons.calendar_today,
                                enabled: false,
                              ),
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
                                    onPressed: _createNotice,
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
                    _documentType == 'notice' ? 'Notices' : _documentType == 'warning' ? 'Warning Letters' : 'Termination Letters',
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (_notices.isEmpty)
                    GlassCard.strong(
                      padding: EdgeInsets.all(40.w),
                      child: Column(
                        children: [
                          Icon(Icons.description_outlined, size: 64.sp, color: AppTheme.mediumGray),
                          SizedBox(height: 16.h),
                          Text(
                            'No documents',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.darkGray,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._notices.map((notice) => _buildNoticeCard(notice)),
                ],
              ),
            ),
    );
  }

  Widget _buildDocTypeTab(String type, String label) {
    final isSelected = _documentType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _documentType = type;
            _fetchData();
          });
        },
        child: GlassCard(
          padding: EdgeInsets.all(16.w),
          child: Text(
            label,
            style: AppTheme.labelLarge.copyWith(
              color: isSelected ? AppTheme.primaryBlue : AppTheme.darkGray,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              fontSize: 14.sp,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget _buildNoticeCard(Map<String, dynamic> notice) {
    final staff = _staff.firstWhere(
      (s) => (s['id'] ?? s['_id']) == notice['staff_id'],
      orElse: () => {'name': 'Unknown'},
    );
    final issueDate = notice['issue_date'] != null
        ? DateTime.tryParse(notice['issue_date'].toString())
        : null;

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
                      (_documentType == 'termination' ? AppTheme.error : AppTheme.warning).withValues(alpha: 0.3),
                      (_documentType == 'termination' ? AppTheme.error : AppTheme.warning).withValues(alpha: 0.1),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _documentType == 'termination' ? Icons.block : Icons.warning,
                  color: _documentType == 'termination' ? AppTheme.error : AppTheme.warning,
                  size: 24.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      staff['name'] ?? 'Unknown',
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      notice['subject'] ?? 'N/A',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.darkGray,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(),
          SizedBox(height: 12.h),
          Text(
            notice['content'] ?? '',
            style: AppTheme.bodyMedium.copyWith(
              fontSize: 14.sp,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Issued: ${issueDate != null ? DateFormat('dd MMM yyyy').format(issueDate) : 'N/A'}',
                style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.mediumGray,
                  fontSize: 11.sp,
                ),
              ),
              GlassButton.secondary(
                label: 'Download',
                icon: Icons.download,
                onPressed: () => _downloadDocument(
                  notice['id']?.toString() ?? notice['_id']?.toString() ?? '',
                  _documentType,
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
    _staffIdController.dispose();
    _subjectController.dispose();
    _contentController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}

