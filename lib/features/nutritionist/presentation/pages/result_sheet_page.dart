import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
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
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => setState(() => _showForm = !_showForm),
        backgroundColor: NeonTheme.neonGreen,
        icon: Icon(_showForm ? Icons.close_rounded : Icons.add_rounded, color: Colors.black),
        label: Text(
          _showForm ? 'Close Form' : 'Upload Sheet',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? Center(
                child: CircularProgressIndicator(color: NeonTheme.neonGreen),
              )
            : RefreshIndicator(
                onRefresh: _fetchResultSheets,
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
                                color: NeonTheme.neonBlue.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.description_rounded,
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
                                    'RESULT SHEETS',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage result sheets',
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
                    // Form Section
                    if (_showForm)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                          child: PremiumCard(
                            padding: EdgeInsets.all(20.w),
                            borderRadius: 20.0,
                            accentColor: NeonTheme.neonBlue,
                            enableGlow: true,
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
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
                                      prefixIcon: Icon(Icons.person_rounded, size: 20.sp),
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
                                      prefixIcon: Icon(Icons.category_rounded, color: Colors.black, size: 20.sp),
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
                                      prefixIcon: Icon(Icons.title_rounded, size: 20.sp),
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
                                      prefixIcon: Icon(Icons.description_rounded, size: 20.sp),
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
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12.r),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(Icons.upload_file_rounded, color: Colors.black, size: 24.sp),
                                          SizedBox(width: 12.w),
                                          Expanded(
                                            child: Text(
                                              _selectedFile != null
                                                  ? _selectedFile!.path.split('/').last
                                                  : 'Select file to upload',
                                              style: TextStyle(
                                                fontSize: 14.sp,
                                                color: Colors.black,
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
                        ),
                      ),
                    // Result Sheets List Section
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                        child: Text(
                          'RESULT SHEETS',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    // Result Sheets List
                    _resultSheets.isEmpty
                        ? SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                              child: PremiumCard(
                                padding: EdgeInsets.all(40.w),
                                borderRadius: 20.0,
                                accentColor: NeonTheme.neonBlue,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.description_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                    SizedBox(height: 20.h),
                                    Text(
                                      'No result sheets',
                                      style: TextStyle(
                                        fontSize: 18.sp,
                                        fontWeight: FontWeight.w700,
                                        color: NeonTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                return Padding(
                                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                  child: _buildResultSheetCard(_resultSheets[index]),
                                );
                              },
                              childCount: _resultSheets.length,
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

  Widget _buildResultSheetCard(Map<String, dynamic> sheet) {
    final resultType = (sheet['result_type'] ?? 'bc').toUpperCase();
    final subtitle = sheet['member_name'] ?? 'N/A';
    if (sheet['description'] != null && sheet['description'].toString().isNotEmpty) {
      subtitle + ' • ${sheet['description']}';
    }
    
    return PremiumListCard(
      title: sheet['title'] ?? 'Unknown',
      subtitle: subtitle,
      trailing: resultType,
      leadingIcon: Icons.description_rounded,
      accentColor: NeonTheme.neonBlue,
      padding: EdgeInsets.all(20.w),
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

