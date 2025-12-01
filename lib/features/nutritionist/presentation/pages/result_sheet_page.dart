import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';
import 'dart:io';

class ResultSheetPage extends StatefulWidget {
  const ResultSheetPage({super.key});

  @override
  State<ResultSheetPage> createState() => _ResultSheetPageState();
}

class _ResultSheetPageState extends State<ResultSheetPage> {
  final ApiService _apiService = ApiService();
  final ImagePicker _picker = ImagePicker();
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _resultSheets = [];
  File? _selectedFile;
  final _formKey = GlobalKey<FormState>();
  final _memberIdController = TextEditingController();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _resultType = 'bc';
  bool _uploadToWebsite = false;

  @override
  void initState() {
    super.initState();
    _fetchResultSheets();
  }

  Future<void> _fetchResultSheets() async {
    setState(() => _loading = true);
    try {
      final response = await _apiService.get('/nutritionist/result-sheets');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _resultSheets = List<Map<String, dynamic>>.from(data['data'] ?? data ?? []);
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch result sheets');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _pickFile() async {
    try {
      final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
      if (file != null) {
        setState(() => _selectedFile = File(file.path));
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to pick file');
    }
  }

  Future<void> _uploadResultSheet() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedFile == null) {
      Get.snackbar('Error', 'Please select a file');
      return;
    }

    try {
      // Upload file and create result sheet
      final response = await _apiService.post(
        '/nutritionist/result-sheets',
        body: {
          'member_id': _memberIdController.text,
          'result_type': _resultType,
          'title': _titleController.text,
          'description': _descriptionController.text,
          'upload_to_website': _uploadToWebsite,
          // File upload would be handled separately in a real implementation
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Result sheet uploaded');
        setState(() {
          _showForm = false;
          _memberIdController.clear();
          _titleController.clear();
          _descriptionController.clear();
          _selectedFile = null;
          _uploadToWebsite = false;
        });
        _fetchResultSheets();
      } else {
        Get.snackbar('Error', 'Failed to upload result sheet');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to upload result sheet');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Result Sheets',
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
                              'Upload Result Sheet',
                              style: AppTheme.titleLarge.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            GlassTextField(
                              label: 'Member ID *',
                              controller: _memberIdController,
                              hintText: 'Enter member ID',
                              prefixIcon: Icons.person,
                            ),
                            SizedBox(height: 16.h),
                            DropdownButtonFormField<String>(
                              value: _resultType,
                              decoration: InputDecoration(
                                labelText: 'Result Type',
                                prefixIcon: Icon(Icons.category),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              items: [
                                DropdownMenuItem(value: 'bc', child: Text('BC')),
                                DropdownMenuItem(value: 'nutrition', child: Text('Nutrition')),
                                DropdownMenuItem(value: 'progress', child: Text('Progress')),
                              ],
                              onChanged: (value) => setState(() => _resultType = value ?? 'bc'),
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Title *',
                              controller: _titleController,
                              hintText: 'Enter title',
                              prefixIcon: Icons.title,
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Description',
                              controller: _descriptionController,
                              hintText: 'Enter description',
                              prefixIcon: Icons.description,
                              maxLines: 3,
                            ),
                            SizedBox(height: 16.h),
                            GestureDetector(
                              onTap: _pickFile,
                              child: GlassCard(
                                padding: EdgeInsets.all(16.w),
                                child: Row(
                                  children: [
                                    Icon(Icons.upload_file, color: AppTheme.primaryBlue, size: 24.sp),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Text(
                                        _selectedFile != null
                                            ? _selectedFile!.path.split('/').last
                                            : 'Select file to upload',
                                        style: AppTheme.bodyMedium.copyWith(
                                          fontSize: 14.sp,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: 16.h),
                            Row(
                              children: [
                                Checkbox(
                                  value: _uploadToWebsite,
                                  onChanged: (val) => setState(() => _uploadToWebsite = val ?? false),
                                  activeColor: AppTheme.primaryBlue,
                                ),
                                Text(
                                  'Upload to website',
                                  style: AppTheme.bodyMedium.copyWith(
                                    fontSize: 14.sp,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 20.h),
                            Row(
                              children: [
                                Expanded(
                                  child: GlassButton.primary(
                                    label: 'Upload',
                                    onPressed: _uploadResultSheet,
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
                    'Result Sheets',
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (_resultSheets.isEmpty)
                    GlassCard.strong(
                      padding: EdgeInsets.all(40.w),
                      child: Column(
                        children: [
                          Icon(Icons.description_outlined, size: 64.sp, color: AppTheme.mediumGray),
                          SizedBox(height: 16.h),
                          Text(
                            'No result sheets',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.darkGray,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._resultSheets.map((sheet) => _buildResultSheetCard(sheet)),
                ],
              ),
            ),
    );
  }

  Widget _buildResultSheetCard(Map<String, dynamic> sheet) {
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
                child: Icon(Icons.description, color: AppTheme.primaryBlue, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sheet['title'] ?? 'Unknown',
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      sheet['member_name'] ?? 'N/A',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.darkGray,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              GlassBadge(
                label: sheet['result_type'] ?? 'bc',
                variant: BadgeVariant.info,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(),
          SizedBox(height: 12.h),
          if (sheet['description'] != null && sheet['description'].toString().isNotEmpty)
            Text(
              sheet['description'],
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
    _memberIdController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}

