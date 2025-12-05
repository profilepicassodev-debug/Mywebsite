import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/services/api_service.dart';

class CrossfitClassesPage extends StatefulWidget {
  const CrossfitClassesPage({super.key});

  @override
  State<CrossfitClassesPage> createState() => _CrossfitClassesPageState();
}

class _CrossfitClassesPageState extends State<CrossfitClassesPage> {
  final ApiService _api = ApiService();
  bool _isLoading = true;
  List<dynamic> _classes = [];
  String _selectedType = 'all';
  String _selectedDate = '';

  final List<String> _classTypes = ['all', 'crossfit', 'spinning', 'hiit', 'functional'];

  @override
  void initState() {
    super.initState();
    _loadClasses();
  }

  Future<void> _loadClasses() async {
    setState(() => _isLoading = true);
    try {
      final response = await _api.get('/crossfit_studio/classes', queryParams: {
        if (_selectedType != 'all') 'class_type': _selectedType,
        if (_selectedDate.isNotEmpty) 'date_from': _selectedDate,
      });
      final data = _api.handleResponse(response);
      setState(() {
        _classes = data is List ? data : (data['data'] ?? []);
      });
    } catch (e) {
      debugPrint('Error loading classes: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'crossfit':
        return const Color(0xFFFF6B35);
      case 'spinning':
        return const Color(0xFF9C27B0);
      case 'hiit':
        return const Color(0xFFF44336);
      case 'functional':
        return const Color(0xFF2196F3);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text('Studio Classes', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w800)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => Get.toNamed('/crossfit-schedule-class'),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Filters
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _classTypes.map((type) {
                          final isSelected = _selectedType == type;
                          return Padding(
                            padding: EdgeInsets.only(right: 8.w),
                            child: GestureDetector(
                              onTap: () {
                                setState(() => _selectedType = type);
                                _loadClasses();
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                                decoration: BoxDecoration(
                                  color: isSelected ? _getTypeColor(type) : Colors.grey.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(20.r),
                                ),
                                child: Text(
                                  type == 'all' ? 'All Classes' : type.toUpperCase(),
                                  style: TextStyle(
                                    color: isSelected ? Colors.white : AppTheme.textPrimary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12.sp,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Classes List
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _classes.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.event_busy_rounded, size: 64.sp, color: Colors.grey),
                              SizedBox(height: 16.h),
                              Text('No classes scheduled', style: AppTheme.bodyLarge.copyWith(color: Colors.grey)),
                              SizedBox(height: 8.h),
                              ElevatedButton.icon(
                                onPressed: () => Get.toNamed('/crossfit-schedule-class'),
                                icon: const Icon(Icons.add),
                                label: const Text('Schedule a Class'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFF6B35),
                                ),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _loadClasses,
                          child: ListView.builder(
                            padding: EdgeInsets.all(16.w),
                            itemCount: _classes.length,
                            itemBuilder: (context, index) {
                              final cls = _classes[index];
                              final enrolled = cls['current_enrollment'] ?? 0;
                              final capacity = cls['max_capacity'] ?? 20;
                              final isFull = enrolled >= capacity;
                              
                              return GlassCard.subtle(
                                margin: EdgeInsets.only(bottom: 12.h),
                                padding: EdgeInsets.all(16.w),
                                onTap: () {
                                  // Navigate to class details
                                },
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                                          decoration: BoxDecoration(
                                            color: _getTypeColor(cls['class_type'] ?? '').withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(4.r),
                                          ),
                                          child: Text(
                                            (cls['class_type'] ?? 'N/A').toString().toUpperCase(),
                                            style: TextStyle(
                                              color: _getTypeColor(cls['class_type'] ?? ''),
                                              fontSize: 10.sp,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        if (isFull)
                                          Container(
                                            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                                            decoration: BoxDecoration(
                                              color: Colors.red.withValues(alpha: 0.1),
                                              borderRadius: BorderRadius.circular(4.r),
                                            ),
                                            child: Text(
                                              'FULL',
                                              style: TextStyle(color: Colors.red, fontSize: 10.sp, fontWeight: FontWeight.w700),
                                            ),
                                          ),
                                      ],
                                    ),
                                    SizedBox(height: 12.h),
                                    Text(
                                      cls['class_name'] ?? 'Unnamed Class',
                                      style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w700, fontSize: 16.sp),
                                    ),
                                    SizedBox(height: 8.h),
                                    Row(
                                      children: [
                                        Icon(Icons.calendar_today_rounded, size: 14.sp, color: AppTheme.textSecondary),
                                        SizedBox(width: 4.w),
                                        Text(
                                          cls['session_date'] ?? 'N/A',
                                          style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                                        ),
                                        SizedBox(width: 16.w),
                                        Icon(Icons.access_time_rounded, size: 14.sp, color: AppTheme.textSecondary),
                                        SizedBox(width: 4.w),
                                        Text(
                                          '${cls['start_time'] ?? ''} - ${cls['end_time'] ?? ''}',
                                          style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 12.h),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(4.r),
                                            child: LinearProgressIndicator(
                                              value: enrolled / capacity,
                                              backgroundColor: Colors.grey.withValues(alpha: 0.2),
                                              valueColor: AlwaysStoppedAnimation<Color>(isFull ? Colors.red : Colors.green),
                                              minHeight: 6.h,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 12.w),
                                        Text(
                                          '$enrolled/$capacity',
                                          style: AppTheme.bodySmall.copyWith(fontWeight: FontWeight.w600),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
