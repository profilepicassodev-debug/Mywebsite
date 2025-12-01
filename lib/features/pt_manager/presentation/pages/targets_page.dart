import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';

class PTTargetsPage extends StatefulWidget {
  const PTTargetsPage({super.key});

  @override
  State<PTTargetsPage> createState() => _PTTargetsPageState();
}

class _PTTargetsPageState extends State<PTTargetsPage> {
  final ApiService _apiService = ApiService();
  List<Map<String, dynamic>> _targets = [];
  List<Map<String, dynamic>> _filteredTargets = [];
  bool _loading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchTargets();
  }

  Future<void> _fetchTargets() async {
    setState(() => _loading = true);
    try {
      final response = await _apiService.get('/pt_manager/pt_targets');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final targetsList = List<Map<String, dynamic>>.from(data is List ? data : (data['data'] ?? []));
        setState(() {
          _targets = targetsList;
          _filteredTargets = targetsList;
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch PT targets');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredTargets = _targets;
      } else {
        _filteredTargets = _targets.where((target) {
          final trainerName = (target['trainer_name'] ?? '').toString().toLowerCase();
          final targetValue = (target['target'] ?? '').toString().toLowerCase();
          final searchLower = query.toLowerCase();
          return trainerName.contains(searchLower) || targetValue.contains(searchLower);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'PT Targets',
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
            onPressed: () {
              // TODO: Navigate to add target
            },
          ),
        ],
      ),
      body: _loading
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: GlassTextField(
                    controller: TextEditingController(text: _searchQuery),
                    hintText: 'Search targets...',
                    prefixIcon: Icons.search,
                    onChanged: _onSearchChanged,
                  ),
                ),
                Expanded(
                  child: _filteredTargets.isEmpty
                      ? Center(
                          child: GlassCard.strong(
                            padding: EdgeInsets.all(40.w),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.track_changes_outlined, size: 64.sp, color: AppTheme.mediumGray),
                                SizedBox(height: 16.h),
                                Text(
                                  'No targets found',
                                  style: AppTheme.titleMedium.copyWith(
                                    color: AppTheme.darkGray,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchTargets,
                          color: AppTheme.primaryBlue,
                          child: ListView.builder(
                            itemCount: _filteredTargets.length,
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            itemBuilder: (context, index) {
                              return _buildTargetCard(_filteredTargets[index]);
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildTargetCard(Map<String, dynamic> target) {
    final progress = (target['progress'] ?? 0).toDouble();
    final progressPercent = progress / 100;
    return GlassCard.strong(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      child: Row(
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
            child: Icon(Icons.track_changes, color: AppTheme.primaryBlue, size: 24.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Trainer: ${target['trainer_name'] ?? 'N/A'}',
                  style: AppTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 16.sp,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Target: ${target['target'] ?? 'N/A'}',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.darkGray,
                    fontSize: 12.sp,
                  ),
                ),
                SizedBox(height: 8.h),
                Row(
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: progressPercent,
                        backgroundColor: AppTheme.mediumGray.withValues(alpha: 0.2),
                        valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
                        minHeight: 8.h,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      '${progress.toStringAsFixed(0)}%',
                      style: AppTheme.bodySmall.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 12.sp,
                      ),
                    ),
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
