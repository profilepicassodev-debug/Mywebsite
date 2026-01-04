import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';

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
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text(
          'Cafe Diet Queue',
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
          : RefreshIndicator(
              onRefresh: _fetchQueue,
              color: NeonTheme.neonGreen,
              backgroundColor: NeonTheme.bgCard,
              child: _queue.isEmpty
                  ? Center(
                      child: Container(
                        padding: EdgeInsets.all(40.w),
                        decoration: NeonTheme.modernCard(),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.queue_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                            SizedBox(height: 16.h),
                            Text(
                              'No items in queue',
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: NeonTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: EdgeInsets.all(16.w),
                      itemCount: _queue.length,
                      separatorBuilder: (_, __) => SizedBox(height: 12.h),
                      itemBuilder: (_, int i) {
                        final Map<String, dynamic> it = _queue[i];
                        return Container(
                          padding: EdgeInsets.all(16.w),
                          decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonBlue),
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Container(
                              width: 40.w,
                              height: 40.w,
                              decoration: NeonTheme.iconContainer(NeonTheme.neonPurple),
                              child: Center(
                                child: Text(
                                  '${i + 1}',
                                  style: TextStyle(
                                    color: NeonTheme.neonPurple,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16.sp,
                                  ),
                                ),
                              ),
                            ),
                            title: Text(
                              it['member']?.toString() ?? 'Unknown Member',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            subtitle: Text(
                              it['meal']?.toString() ?? 'N/A',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: NeonTheme.textSecondary,
                              ),
                            ),
                            trailing: Icon(Icons.chevron_right_rounded, color: NeonTheme.neonBlue),
                            onTap: () {
                              Get.snackbar('Info', 'View details for ${it['member']}', backgroundColor: NeonTheme.bgCard, colorText: Colors.white);
                            },
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
