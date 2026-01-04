import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import 'dart:io';

class ResultSheetPage extends StatefulWidget {
  const ResultSheetPage({super.key});

  @override
  State<ResultSheetPage> createState() => _ResultSheetPageState();
}

class _ResultSheetPageState extends State<ResultSheetPage> {
  final apiService = api.ApiService();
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
      final response = await apiService.get('/nutrition/result-sheets');
      final data = apiService.handleResponse(response);
      List<Map<String, dynamic>> sheetsList = [];
      if (data is Map<String, dynamic>) {
        final sheetsData = data['data'];
        if (sheetsData is List) {
          sheetsList = (sheetsData as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }
      setState(() {
        _resultSheets = sheetsList;
        _loading = false;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch result sheets');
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
      final response = await apiService.post(
        '/nutrition/result-sheets',
        body: {
          'member_id': _memberIdController.text,
          'result_type': _resultType,
          'title': _titleController.text,
          'description': _descriptionController.text,
          'upload_to_website': _uploadToWebsite,
        },
      );

      final result = apiService.handleResponse(response);
      if (result['success'] != false) {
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
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text(
          'Result Sheets',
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
              onRefresh: _fetchResultSheets,
              color: NeonTheme.neonGreen,
              backgroundColor: NeonTheme.bgCard,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_showForm)
                      Container(
                        padding: EdgeInsets.all(20.w),
                        margin: EdgeInsets.only(bottom: 16.h),
                        decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonBlue),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Upload Result Sheet',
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
                                  prefixIcon: Icon(Icons.person_rounded),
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
                              DropdownButtonFormField<String>(
                                value: _resultType,
                                style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                decoration: InputDecoration(
                                  labelText: 'Result Type',
                                  prefixIcon: Icon(Icons.category_rounded, color: Colors.black),
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                ),
                                dropdownColor: Colors.white,
                                items: [
                                  DropdownMenuItem(value: 'bc', child: Text('BC')),
                                  DropdownMenuItem(value: 'nutrition', child: Text('Nutrition')),
                                  DropdownMenuItem(value: 'progress', child: Text('Progress')),
                                ],
                                onChanged: (value) => setState(() => _resultType = value ?? 'bc'),
                              ),
                              SizedBox(height: 16.h),
                              TextFormField(
                                controller: _titleController,
                                style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                decoration: InputDecoration(
                                  labelText: 'Title *',
                                  hintText: 'Enter title',
                                  prefixIcon: Icon(Icons.title_rounded),
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter title';
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: 16.h),
                              TextFormField(
                                controller: _descriptionController,
                                style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                maxLines: 3,
                                decoration: InputDecoration(
                                  labelText: 'Description',
                                  hintText: 'Enter description',
                                  prefixIcon: Icon(Icons.description_rounded),
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                ),
                              ),
                              SizedBox(height: 16.h),
                              GestureDetector(
                                onTap: _pickFile,
                                child: Container(
                                  padding: EdgeInsets.all(16.w),
                                  decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonBlue),
                                  child: Row(
                                    children: [
                                      Icon(Icons.upload_file_rounded, color: NeonTheme.neonBlue, size: 24.sp),
                                      SizedBox(width: 12.w),
                                      Expanded(
                                        child: Text(
                                          _selectedFile != null
                                              ? _selectedFile!.path.split('/').last
                                              : 'Select file to upload',
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            color: Colors.white,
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
                                    activeColor: NeonTheme.neonGreen,
                                    checkColor: Colors.black,
                                  ),
                                  Text(
                                    'Upload to website',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 20.h),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: _uploadResultSheet,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: NeonTheme.neonGreen,
                                        foregroundColor: Colors.black,
                                        padding: EdgeInsets.symmetric(vertical: 16.h),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12.r),
                                        ),
                                      ),
                                      child: Text('Upload', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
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
                    Text(
                      'Result Sheets',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    if (_resultSheets.isEmpty)
                      Container(
                        padding: EdgeInsets.all(40.w),
                        decoration: NeonTheme.modernCard(),
                        child: Column(
                          children: [
                            Icon(Icons.description_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                            SizedBox(height: 16.h),
                            Text(
                              'No result sheets',
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: NeonTheme.textSecondary,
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
            ),
    );
  }

  Widget _buildResultSheetCard(Map<String, dynamic> sheet) {
    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonBlue),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: NeonTheme.iconContainer(NeonTheme.neonBlue),
                child: Icon(Icons.description_rounded, color: NeonTheme.neonBlue, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sheet['title'] ?? 'Unknown',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16.sp,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      sheet['member_name'] ?? 'N/A',
                      style: TextStyle(
                        color: NeonTheme.textSecondary,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              Chip(
                label: Text((sheet['result_type'] ?? 'bc').toUpperCase(), style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold)),
                backgroundColor: NeonTheme.neonBlue.withOpacity(0.2),
                labelStyle: TextStyle(color: NeonTheme.neonBlue),
                side: BorderSide(color: NeonTheme.neonBlue.withOpacity(0.5)),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(color: NeonTheme.bgCardLight),
          SizedBox(height: 12.h),
          if (sheet['description'] != null && sheet['description'].toString().isNotEmpty)
            Text(
              sheet['description'],
              style: TextStyle(
                fontSize: 14.sp,
                color: NeonTheme.textSecondary,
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

