import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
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
                        color: NeonTheme.neonBlue.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        Icons.notifications_rounded,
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
                            'NOTICE TO STAFF',
                            style: NeonTheme.headlineSmall.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w900,
                              height: 1.2,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Manage staff notices',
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
            // Content placeholder - removed to fix build error
          ],
        ),
      ),
    );
  }

  Widget _buildNoticeCard(Map<String, dynamic> notice) {
    final staff = _staff.firstWhere(
      (s) => (s['id'] ?? s['_id']) == notice['staff_id'],
      orElse: () => {'name': 'Unknown'},
    );
    final accentColor = _documentType == 'termination' ? NeonTheme.neonRed : (_documentType == 'warning' ? NeonTheme.neonYellow : NeonTheme.neonBlue);

    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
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
              SizedBox(width: 12.w),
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
                    SizedBox(height: 4.h),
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
              color: Colors.white,
              fontSize: 13.sp,
            ),
          ),
          SizedBox(height: 12.h),
          ElevatedButton.icon(
            onPressed: () => _downloadDocument(
              notice['id']?.toString() ?? notice['_id']?.toString() ?? '',
              _documentType,
            ),
            icon: Icon(Icons.download_rounded, size: 18.sp),
            label: Text('Download', style: TextStyle(fontSize: 12.sp)),
            style: ElevatedButton.styleFrom(
              backgroundColor: accentColor,
              foregroundColor: Colors.black,
              padding: EdgeInsets.symmetric(vertical: 14.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
          ),
        ],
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

  @override
  void dispose() {
    _staffIdController.dispose();
    _subjectController.dispose();
    _contentController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}

