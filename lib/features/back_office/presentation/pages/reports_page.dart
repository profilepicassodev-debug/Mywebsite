import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';

class BackOfficeReportsPage extends StatefulWidget {
  const BackOfficeReportsPage({super.key});

  @override
  State<BackOfficeReportsPage> createState() => _BackOfficeReportsPageState();
}

class _BackOfficeReportsPageState extends State<BackOfficeReportsPage> {
  List<Map<String, dynamic>> _reports = [];
  bool _isLoading = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadReports();
    _searchController.addListener(() {
      _onSearchChanged(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadReports() async {
    setState(() => _isLoading = true);
    try {
      final response = await api.backOfficeApi.getReports();
      List<Map<String, dynamic>> reportsList = [];
      if (response is List) {
        reportsList = (response as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      } else if (response is Map) {
        final data = (response as Map)['data'];
        if (data != null && data is List) {
          reportsList = (data as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }
      setState(() {
        _reports = reportsList;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to load reports: ${e.toString()}');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
  }

  List<Map<String, dynamic>> get _filteredReports {
    if (_searchQuery.isEmpty) return _reports;
    final query = _searchQuery.toLowerCase();
    return _reports.where((report) {
      final title = (report['title'] ?? report['report_type'] ?? '').toString().toLowerCase();
      final date = (report['date'] ?? report['created_at'] ?? '').toString().toLowerCase();
      return title.contains(query) || date.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text(
          'Reports',
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: NeonTheme.neonGreen),
            onPressed: _loadReports,
          ),
        ],
      ),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(color: NeonTheme.neonGreen),
            )
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(100.r),
                    ),
                    child: TextField(
                      controller: _searchController,
                      style: TextStyle(color: Colors.black, fontSize: 15.sp, fontWeight: FontWeight.w500),
                      decoration: InputDecoration(
                        hintText: 'Search reports...',
                        hintStyle: TextStyle(color: Colors.black54, fontSize: 15.sp),
                        prefixIcon: Icon(Icons.search_rounded, color: Colors.black, size: 22.sp),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadReports,
                    color: NeonTheme.neonGreen,
                    backgroundColor: NeonTheme.bgCard,
                    child: _filteredReports.isEmpty
                        ? Center(
                            child: Container(
                              padding: EdgeInsets.all(40.w),
                              decoration: NeonTheme.modernCard(),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.assessment_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                                  SizedBox(height: 16.h),
                                  Text(
                                    _searchQuery.isEmpty
                                        ? 'No reports found'
                                        : 'No matching reports',
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            itemCount: _filteredReports.length,
                            itemBuilder: (context, index) {
                              return _buildReportCard(_filteredReports[index]);
                            },
                          ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildReportCard(Map<String, dynamic> report) {
    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonBlue),
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            decoration: NeonTheme.iconContainer(NeonTheme.neonBlue),
            child: Icon(Icons.assessment_rounded, color: NeonTheme.neonBlue, size: 24.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  report['title'] ?? report['report_type'] ?? 'Report',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16.sp,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  report['date'] ?? report['created_at'] ?? '',
                  style: TextStyle(
                    color: NeonTheme.textSecondary,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_rounded, color: NeonTheme.neonBlue, size: 24.sp),
        ],
      ),
    );
  }
}
