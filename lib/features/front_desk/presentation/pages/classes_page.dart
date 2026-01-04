import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';

class FrontDeskClassesPage extends StatefulWidget {
  const FrontDeskClassesPage({super.key});

  @override
  State<FrontDeskClassesPage> createState() => _FrontDeskClassesPageState();
}

class _FrontDeskClassesPageState extends State<FrontDeskClassesPage> {
  List<Map<String, dynamic>> _classes = [];
  List<Map<String, dynamic>> _filteredClasses = [];
  bool _loading = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchClasses();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchClasses() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching classes...');
      final response = await api.ApiService().get('/classes');
      final data = api.ApiService().handleResponse(response);
      print('✅ Classes response: ${data.runtimeType}');
      
      List<Map<String, dynamic>> classesList = [];
      if (data is List) {
        classesList = (data as List).map((item) {
          if (item is Map<String, dynamic>) {
            return item;
          }
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      } else if (data is Map) {
        final listData = data['data'];
        if (listData is List) {
          classesList = (listData as List).map((item) {
            if (item is Map<String, dynamic>) {
              return item;
            }
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }
      
      print('✅ Parsed ${classesList.length} classes');
      setState(() {
        _classes = classesList;
        _filteredClasses = classesList;
      });
    } catch (e) {
      print('❌ Error fetching classes: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to fetch classes. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      setState(() {
        _classes = [];
        _filteredClasses = [];
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredClasses = _classes;
      } else {
        _filteredClasses = _classes.where((classItem) {
          final name = (classItem['name'] ?? '').toString().toLowerCase();
          final instructor = (classItem['instructor'] ?? classItem['instructor_name'] ?? '').toString().toLowerCase();
          final time = (classItem['time'] ?? classItem['start_time'] ?? '').toString().toLowerCase();
          final searchLower = query.toLowerCase();
          return name.contains(searchLower) || instructor.contains(searchLower) || time.contains(searchLower);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text('Classes', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: _fetchClasses,
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonPurple))
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: TextField(
                      controller: _searchController,
                      style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                      decoration: InputDecoration(
                        hintText: 'Search classes...',
                        hintStyle: TextStyle(color: NeonTheme.textSecondary),
                        prefixIcon: Icon(Icons.search_rounded, color: NeonTheme.textSecondary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.95),
                      ),
                      onChanged: _onSearchChanged,
                    ),
                  ),
                ),
                Expanded(
                  child: _filteredClasses.isEmpty
                      ? Center(
                          child: Container(
                            padding: EdgeInsets.all(40.w),
                            decoration: BoxDecoration(
                              color: NeonTheme.bgCard,
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.fitness_center_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                                SizedBox(height: 16.h),
                                Text(
                                  'No classes found',
                                  style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600, color: NeonTheme.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchClasses,
                          color: NeonTheme.neonPurple,
                          child: ListView.builder(
                            itemCount: _filteredClasses.length,
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            itemBuilder: (context, index) {
                              return _buildClassCard(_filteredClasses[index]);
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildClassCard(Map<String, dynamic> classItem) {
    final name = classItem['name'] ?? 'Unknown';
    final instructor = classItem['instructor'] ?? classItem['instructor_name'] ?? 'N/A';
    final time = classItem['time'] ?? classItem['start_time'] ?? 'N/A';
    final duration = classItem['duration'] ?? classItem['end_time'] ?? '';

    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: NeonTheme.neonPurple.withOpacity(0.2), width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 56.w,
            height: 56.w,
            decoration: BoxDecoration(
              color: NeonTheme.neonPurple.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(Icons.fitness_center_rounded, color: NeonTheme.neonPurple, size: 28.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                SizedBox(height: 6.h),
                Row(
                  children: [
                    Icon(Icons.person_rounded, size: 14.sp, color: NeonTheme.textSecondary),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Text(
                        'Instructor: $instructor',
                        style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Icon(Icons.access_time_rounded, size: 14.sp, color: NeonTheme.textSecondary),
                    SizedBox(width: 4.w),
                    Text(
                      time,
                      style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                    ),
                    if (duration.toString().isNotEmpty) ...[
                      SizedBox(width: 8.w),
                      Text(
                        duration.toString(),
                        style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
