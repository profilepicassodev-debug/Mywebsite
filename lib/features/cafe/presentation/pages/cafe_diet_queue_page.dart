import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class CafeDietQueuePage extends StatefulWidget {
  const CafeDietQueuePage({super.key});

  @override
  State<CafeDietQueuePage> createState() => _CafeDietQueuePageState();
}

class _CafeDietQueuePageState extends State<CafeDietQueuePage> {
  List<Map<String, dynamic>> _queue = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchQueue();
  }

  Future<void> _fetchQueue() async {
    setState(() => _loading = true);
    try {
      final apiService = api.ApiService();
      final response = await apiService.get('/cafe/diet-queue');
      final data = apiService.handleResponse(response);
      List<Map<String, dynamic>> queueList = [];
      if (data is Map<String, dynamic>) {
        final queueData = data['data'];
        if (queueData is List) {
          queueList = (queueData as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      } else if (data is List) {
        queueList = (data as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      }
      setState(() {
        _queue = queueList;
        _loading = false;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch diet queue');
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
            : RefreshIndicator(
                onRefresh: _fetchQueue,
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
                                color: NeonTheme.neonPurple.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.queue_rounded,
                                color: NeonTheme.neonPurple,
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
                                    'CAFE DIET QUEUE',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'View diet queue',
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
                    // Queue List
                    ...(_queue.isEmpty
                        ? [
                            SliverFillRemaining(
                              child: Center(
                                child: Container(
                                  padding: EdgeInsets.all(40.w),
                                  child: PremiumCard(
                                    padding: EdgeInsets.all(40.w),
                                    borderRadius: 20.0,
                                    accentColor: NeonTheme.neonPurple,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.queue_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                        SizedBox(height: 20.h),
                                        Text(
                                          'No items in queue',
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
                              ),
                            ),
                          ]
                        : [
                            SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final item = _queue[index];
                                  return Padding(
                                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          width: 40.w,
                                          height: 40.w,
                                          margin: EdgeInsets.only(right: 12.w),
                                          decoration: BoxDecoration(
                                            color: NeonTheme.neonPurple.withOpacity(0.2),
                                            borderRadius: BorderRadius.circular(12.r),
                                          ),
                                          child: Center(
                                            child: Text(
                                              '${index + 1}',
                                              style: TextStyle(
                                                color: NeonTheme.neonPurple,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16.sp,
                                              ),
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: PremiumListCard(
                                            title: item['member_name'] ?? 'Unknown',
                                            subtitle: item['plan_name'] ?? 'Diet Plan',
                                            leadingIcon: Icons.queue_rounded,
                                            accentColor: NeonTheme.neonPurple,
                                            padding: EdgeInsets.all(20.w),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                                childCount: _queue.length,
                              ),
                            ),
                          ]),
                    // Bottom padding for FAB
                    SliverToBoxAdapter(child: SizedBox(height: 80.h)),
                  ],
                ),
              ),
      ),
    );
  }
}