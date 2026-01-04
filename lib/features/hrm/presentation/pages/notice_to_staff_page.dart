import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import 'package:intl/intl.dart';

class NoticeToStaffPage extends StatefulWidget {
  const NoticeToStaffPage({super.key});

  @override
  State<NoticeToStaffPage> createState() => _NoticeToStaffPageState();
}

class _NoticeToStaffPageState extends State<NoticeToStaffPage> {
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
      dynamic noticesResponse;
      if (_documentType == 'notice') {
        noticesResponse = await api.hrmApi.getNotices();
      } else if (_documentType == 'warning') {
        noticesResponse = await api.hrmApi.getWarningLetters();
      } else {
        noticesResponse = await api.hrmApi.getTerminationLetters();
      }
      final staffResponse = await api.staffApi.getAll();

      final noticesData = noticesResponse;
      final staffData = staffResponse;

      List<Map<String, dynamic>> noticesList = [];
      if (noticesData is Map) {
        final data = noticesData['data'];
        if (data is List) {
          noticesList = (data as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      } else if (noticesData is List) {
        noticesList = (noticesData as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      }

      List<Map<String, dynamic>> staffList = [];
      if (staffData is Map) {
        final mapData = staffData as Map;
        final data = mapData['data'];
        if (data != null && data is List) {
          staffList = (data as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      } else if (staffData is List) {
        staffList = (staffData as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      }

      setState(() {
        _notices = noticesList;
        _staff = staffList;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch data');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _createNotice() async {
    if (!_formKey.currentState!.validate()) return;
    if (_issueDate == null) {
      Get.snackbar('Error', 'Please select issue date', backgroundColor: NeonTheme.bgCard, colorText: Colors.white);
      return;
    }

    try {
      final data = {
        'staff_id': _staffIdController.text,
        'subject': _subjectController.text,
        'content': _contentController.text,
        'issue_date': _issueDate!.toIso8601String().split('T')[0],
        'notes': _notesController.text,
      };

      Map<String, dynamic> result;
      if (_documentType == 'notice') {
        result = await api.hrmApi.createNotice(data);
      } else if (_documentType == 'warning') {
        result = await api.hrmApi.createWarningLetter(data);
      } else {
        result = await api.hrmApi.createTerminationLetter(data);
      }
      if (result['success'] != false) {
        Get.snackbar('Success', 'Document created', backgroundColor: NeonTheme.bgCard, colorText: Colors.white);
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
      // Download functionality - using direct API call for download endpoint
      final apiService = api.ApiService();
      final endpoint = type == 'notice'
          ? '/hrm/notices/$documentId/download'
          : type == 'warning'
              ? '/hrm/warning_letters/$documentId/download'
              : '/hrm/termination_letters/$documentId/download';
      final response = await apiService.get(endpoint);
      final result = apiService.handleResponse(response);
      if (result['success'] != false) {
        Get.snackbar('Success', 'Document downloaded', backgroundColor: NeonTheme.bgCard, colorText: Colors.white);
      } else {
        Get.snackbar('Error', 'Failed to download document');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to download document');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text(
          'Notice to Staff',
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.add_rounded, color: NeonTheme.neonGreen),
            onPressed: () => setState(() => _showForm = !_showForm),
          ),
        ],
      ),
      body: _loading
          ? Center(
              child: CircularProgressIndicator(color: NeonTheme.neonGreen),
            )
          : RefreshIndicator(
              onRefresh: _fetchData,
              color: NeonTheme.neonGreen,
              backgroundColor: NeonTheme.bgCard,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(NeonTheme.spacingLG),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _buildDocTypeTab('notice', 'Notices'),
                        SizedBox(width: NeonTheme.spacingSM),
                        _buildDocTypeTab('warning', 'Warnings'),
                        SizedBox(width: NeonTheme.spacingSM),
                        _buildDocTypeTab('termination', 'Terminations'),
                      ],
                    ),
                    SizedBox(height: NeonTheme.spacing2XL),
                    if (_showForm)
                      Container(
                        padding: EdgeInsets.all(NeonTheme.spacingXL),
                        margin: EdgeInsets.only(bottom: NeonTheme.spacingLG),
                        decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonBlue),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Create ${_documentType == 'notice' ? 'Notice' : _documentType == 'warning' ? 'Warning Letter' : 'Termination Letter'}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18.sp,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 20.h),
                              DropdownButtonFormField<String>(
                                value: _staffIdController.text.isNotEmpty ? _staffIdController.text : null,
                                style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                decoration: InputDecoration(
                                  labelText: 'Staff *',
                                  prefixIcon: Icon(Icons.person_rounded, color: Colors.black),
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                ),
                                dropdownColor: Colors.white,
                                items: _staff.map((s) => DropdownMenuItem(
                                  value: s['id']?.toString() ?? s['_id']?.toString(),
                                  child: Text(s['name'] ?? 'Unknown', style: TextStyle(color: Colors.black)),
                                )).toList(),
                                onChanged: (value) => setState(() => _staffIdController.text = value ?? ''),
                                validator: (value) => value == null || value.isEmpty ? 'Please select staff' : null,
                              ),
                              SizedBox(height: NeonTheme.spacingLG),
                              TextFormField(
                                controller: _subjectController,
                                style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                decoration: InputDecoration(
                                  labelText: 'Subject *',
                                  hintText: 'Enter subject',
                                  prefixIcon: Icon(Icons.subject_rounded, color: Colors.black),
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                ),
                                validator: (value) => value == null || value.isEmpty ? 'Please enter subject' : null,
                              ),
                              SizedBox(height: NeonTheme.spacingLG),
                              TextFormField(
                                controller: _contentController,
                                style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                maxLines: 5,
                                decoration: InputDecoration(
                                  labelText: 'Content *',
                                  hintText: 'Enter content',
                                  prefixIcon: Icon(Icons.description_rounded, color: Colors.black),
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                ),
                                validator: (value) => value == null || value.isEmpty ? 'Please enter content' : null,
                              ),
                              SizedBox(height: NeonTheme.spacingLG),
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
                                child: TextFormField(
                                  controller: TextEditingController(
                                    text: _issueDate != null
                                        ? DateFormat('yyyy-MM-dd').format(_issueDate!)
                                        : '',
                                  ),
                                  style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                  enabled: false,
                                  decoration: InputDecoration(
                                    labelText: 'Issue Date *',
                                    hintText: 'Select date',
                                    prefixIcon: Icon(Icons.calendar_today_rounded, color: Colors.black),
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: NeonTheme.spacingLG),
                              TextFormField(
                                controller: _notesController,
                                style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                maxLines: 3,
                                decoration: InputDecoration(
                                  labelText: 'Notes',
                                  hintText: 'Additional notes',
                                  prefixIcon: Icon(Icons.note_rounded, color: Colors.black),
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
                                      onPressed: _createNotice,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: NeonTheme.neonGreen,
                                        foregroundColor: Colors.black,
                                        padding: EdgeInsets.symmetric(vertical: NeonTheme.spacingLG),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12.r),
                                        ),
                                      ),
                                      child: Text('Create', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                  SizedBox(width: NeonTheme.spacingMD),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () => setState(() => _showForm = false),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: NeonTheme.bgCardLight,
                                        foregroundColor: Colors.white,
                                        padding: EdgeInsets.symmetric(vertical: NeonTheme.spacingLG),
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
                    Text(
                      _documentType == 'notice' ? 'Notices' : _documentType == 'warning' ? 'Warning Letters' : 'Termination Letters',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18.sp,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: NeonTheme.spacingMD),
                    if (_notices.isEmpty)
                      Container(
                        padding: EdgeInsets.all(NeonTheme.spacing4XL),
                        decoration: NeonTheme.modernCard(),
                        child: Column(
                          children: [
                            Icon(Icons.description_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                            SizedBox(height: NeonTheme.spacingLG),
                            Text(
                              'No documents',
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: NeonTheme.textSecondary,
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
            ),
    );
  }

  Widget _buildDocTypeTab(String type, String label) {
    final isSelected = _documentType == type;
    final accentColor = type == 'notice' ? NeonTheme.neonBlue : (type == 'warning' ? NeonTheme.neonYellow : NeonTheme.neonRed);
    
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _documentType = type;
            _fetchData();
          });
        },
        child: Container(
          padding: EdgeInsets.all(NeonTheme.spacingLG),
          decoration: NeonTheme.pillButton(color: accentColor, isActive: isSelected),
          child: Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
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
    final accentColor = _documentType == 'termination' ? NeonTheme.neonRed : (_documentType == 'warning' ? NeonTheme.neonYellow : NeonTheme.neonBlue);

    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: NeonTheme.spacingMD),
      decoration: NeonTheme.modernCard(accentColor: accentColor),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: NeonTheme.iconContainer(accentColor),
                child: Icon(
                  _documentType == 'termination' ? Icons.block_rounded : (_documentType == 'warning' ? Icons.warning_rounded : Icons.description_rounded),
                  color: accentColor,
                  size: 24.sp,
                ),
              ),
              SizedBox(width: NeonTheme.spacingMD),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      staff['name'] ?? 'Unknown',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16.sp,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: NeonTheme.spacingXS),
                    Text(
                      notice['subject'] ?? 'N/A',
                      style: TextStyle(
                        color: NeonTheme.textSecondary,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(color: NeonTheme.bgCardLight),
          SizedBox(height: 12.h),
          Text(
            notice['content'] ?? '',
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.white,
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
                style: TextStyle(
                  color: NeonTheme.textSecondary,
                  fontSize: 11.sp,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _downloadDocument(
                  notice['id']?.toString() ?? notice['_id']?.toString() ?? '',
                  _documentType,
                ),
                icon: Icon(Icons.download_rounded, size: 16.sp),
                label: Text('Download', style: TextStyle(fontSize: 12.sp)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentColor,
                  foregroundColor: Colors.black,
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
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

