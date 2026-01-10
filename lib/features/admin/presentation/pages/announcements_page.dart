import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/widgets/premium_card.dart';
import 'package:intl/intl.dart';

class AnnouncementsPage extends StatefulWidget {
  const AnnouncementsPage({super.key});

  @override
  State<AnnouncementsPage> createState() => _AnnouncementsPageState();
}

class _AnnouncementsPageState extends State<AnnouncementsPage> {
  List<Map<String, dynamic>> _announcements = [];
  bool _loading = true;
  String _searchQuery = '';
  String _statusFilter = 'all';

  @override
  void initState() {
    super.initState();
    _fetchAnnouncements();
  }

  Future<void> _fetchAnnouncements() async {
    setState(() => _loading = true);
    try {
      final params = <String, String>{};
      if (_statusFilter != 'all') params['status'] = _statusFilter;
      
      final response = await api.announcementsApi.getAll(params: params);
      List<Map<String, dynamic>> announcementsList = [];
      
      if (response is List) {
        announcementsList = List<Map<String, dynamic>>.from(response);
      } else {
        try {
          final mapResponse = response as Map;
          final data = mapResponse['data'];
          if (data != null && data is List) {
            announcementsList = List<Map<String, dynamic>>.from((data as List).map((e) => e as Map<String, dynamic>));
          }
        } catch (e) {
          announcementsList = [];
        }
      }
      
      setState(() {
        _announcements = announcementsList;
        _loading = false;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to load announcements: ${e.toString()}');
      setState(() => _loading = false);
    }
  }

  List<Map<String, dynamic>> get _filteredAnnouncements {
    var filtered = _announcements;
    
    if (_statusFilter != 'all') {
      filtered = filtered.where((a) => (a['status'] ?? 'draft') == _statusFilter).toList();
    }
    
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((a) {
        final title = (a['title'] ?? '').toString().toLowerCase();
        final message = (a['message'] ?? '').toString().toLowerCase();
        final query = _searchQuery.toLowerCase();
        return title.contains(query) || message.contains(query);
      }).toList();
    }
    
    return filtered;
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'success':
        return NeonTheme.neonGreen;
      case 'warning':
        return NeonTheme.neonYellow;
      case 'error':
        return NeonTheme.neonRed;
      default:
        return NeonTheme.neonBlue;
    }
  }

  void _showAnnouncementDialog({Map<String, dynamic>? announcement}) {
    final titleController = TextEditingController(text: announcement?['title'] ?? '');
    final messageController = TextEditingController(text: announcement?['message'] ?? '');
    String selectedType = announcement?['type'] ?? 'info';
    String selectedStatus = announcement?['status'] ?? 'draft';

    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(NeonTheme.spacing2XL),
        decoration: BoxDecoration(
          color: NeonTheme.bgCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                announcement == null ? 'NEW ANNOUNCEMENT' : 'EDIT ANNOUNCEMENT',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 20.sp,
                  color: Colors.white,
                  letterSpacing: 2.0,
                ),
              ),
              SizedBox(height: NeonTheme.spacing2XL),
              _buildDialogField(
                controller: titleController,
                hint: 'Title',
                icon: Icons.title_rounded,
              ),
              SizedBox(height: NeonTheme.spacingLG),
              _buildDialogField(
                controller: messageController,
                hint: 'Message',
                icon: Icons.message_rounded,
                maxLines: 4,
              ),
              SizedBox(height: NeonTheme.spacingLG),
              _buildDialogDropdown(
                value: selectedType,
                hint: 'Type',
                items: ['info', 'success', 'warning', 'error', 'promotion'],
                onChanged: (value) => setState(() => selectedType = value ?? 'info'),
              ),
              SizedBox(height: NeonTheme.spacingLG),
              _buildDialogDropdown(
                value: selectedStatus,
                hint: 'Status',
                items: ['draft', 'scheduled', 'sent'],
                onChanged: (value) => setState(() => selectedStatus = value ?? 'draft'),
              ),
              SizedBox(height: NeonTheme.spacing2XL),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Get.back(),
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: NeonTheme.spacingMD),
                        decoration: BoxDecoration(
                          color: NeonTheme.bgCardLight,
                          borderRadius: BorderRadius.circular(100.r),
                        ),
                        child: Center(
                          child: Text(
                            'CANCEL',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: NeonTheme.spacingMD),
                  Expanded(
                    child: GestureDetector(
                      onTap: () async {
                        try {
                          final data = {
                            'title': titleController.text.trim(),
                            'message': messageController.text.trim(),
                            'type': selectedType,
                            'status': selectedStatus,
                          };

                          if (announcement == null) {
                            await api.announcementsApi.create(data);
                            Get.snackbar('Success', 'Announcement created successfully');
                          } else {
                            await api.announcementsApi.update(announcement['id'], data);
                            Get.snackbar('Success', 'Announcement updated successfully');
                          }
                          Get.back();
                          _fetchAnnouncements();
                        } catch (e) {
                          Get.snackbar('Error', 'Failed to save: ${e.toString()}');
                        }
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: NeonTheme.spacingMD),
                        decoration: BoxDecoration(
                          color: NeonTheme.neonGreen,
                          borderRadius: BorderRadius.circular(100.r),
                        ),
                        child: Center(
                          child: Text(
                            announcement == null ? 'CREATE' : 'UPDATE',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w800,
                              color: Colors.black,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  Widget _buildDialogField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: TextStyle(color: Colors.black, fontSize: 15.sp, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.black54, fontSize: 15.sp),
          prefixIcon: Icon(icon, color: Colors.black, size: 22.sp),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG, vertical: NeonTheme.spacingLG),
        ),
      ),
    );
  }

  Widget _buildDialogDropdown({
    required String value,
    required String hint,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.black54, fontSize: 15.sp),
          border: InputBorder.none,
        ),
        dropdownColor: Colors.white,
        style: TextStyle(color: Colors.black, fontSize: 15.sp, fontWeight: FontWeight.w500),
        items: items
            .map((item) => DropdownMenuItem(
                  value: item,
                  child: Text(item.toUpperCase()),
                ))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAnnouncementDialog(),
        backgroundColor: NeonTheme.neonGreen,
        icon: Icon(Icons.add_rounded, color: Colors.black),
        label: Text(
          'New Announcement',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonGreen),
                  strokeWidth: 3,
                ),
              )
            : RefreshIndicator(
                onRefresh: _fetchAnnouncements,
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
                                color: NeonTheme.neonGreen.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.campaign_rounded,
                                color: NeonTheme.neonGreen,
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
                                    'ANNOUNCEMENTS',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage announcements',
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
                    // Search Section
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          decoration: BoxDecoration(
                            color: NeonTheme.bgCard,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: NeonTheme.bgCardLight),
                          ),
                          child: TextField(
                            onChanged: (value) => setState(() => _searchQuery = value),
                            style: NeonTheme.bodyMedium,
                            decoration: InputDecoration(
                              hintText: 'Search announcements...',
                              hintStyle: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                              prefixIcon: Icon(Icons.search, color: NeonTheme.neonGreen, size: 22.sp),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Filter Pills
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildFilterPill('All', 'all'),
                              SizedBox(width: 12.w),
                              _buildFilterPill('Draft', 'draft'),
                              SizedBox(width: 12.w),
                              _buildFilterPill('Scheduled', 'scheduled'),
                              SizedBox(width: 12.w),
                              _buildFilterPill('Sent', 'sent'),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Announcements List
                    _filteredAnnouncements.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: Container(
                                padding: EdgeInsets.all(40.w),
                                child: PremiumCard(
                                  padding: EdgeInsets.all(40.w),
                                  borderRadius: 20.0,
                                  accentColor: NeonTheme.neonGreen,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.notifications_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        'No announcements found',
                                        style: TextStyle(
                                          fontSize: 18.sp,
                                          fontWeight: FontWeight.w700,
                                          color: NeonTheme.textSecondary,
                                        ),
                                      ),
                                      SizedBox(height: 8.h),
                                      Text(
                                        'Pull down to refresh',
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          color: NeonTheme.textTertiary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                return Padding(
                                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                  child: _buildAnnouncementCard(_filteredAnnouncements[index]),
                                );
                              },
                              childCount: _filteredAnnouncements.length,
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

  Widget _buildFilterPill(String label, String value) {
    final isActive = _statusFilter == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _statusFilter = value;
        });
        _fetchAnnouncements();
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingXL, vertical: NeonTheme.spacingMD),
        decoration: BoxDecoration(
          color: isActive ? NeonTheme.neonGreen : NeonTheme.bgCard,
          borderRadius: BorderRadius.circular(100.r),
        ),
        child: Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
            color: isActive ? Colors.black : NeonTheme.textSecondary,
            letterSpacing: 1.0,
          ),
        ),
      ),
    );
  }

  Widget _buildAnnouncementCard(Map<String, dynamic> announcement) {
    final typeColor = _getTypeColor(announcement['type'] ?? 'info');
    final status = announcement['status'] ?? 'draft';
    
    Color statusColor;
    switch (status) {
      case 'sent':
        statusColor = NeonTheme.neonGreen;
        break;
      case 'scheduled':
        statusColor = NeonTheme.neonYellow;
        break;
      default:
        statusColor = NeonTheme.textTertiary;
    }
    
    return GestureDetector(
      onTap: () => _showAnnouncementDialog(announcement: announcement),
      child: Container(
        margin: EdgeInsets.only(bottom: NeonTheme.spacingLG),
        padding: EdgeInsets.all(NeonTheme.spacingLG),
        decoration: BoxDecoration(
          color: NeonTheme.bgCard,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: typeColor.withOpacity(0.2), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 50.w,
                  height: 50.w,
                  decoration: BoxDecoration(
                    color: typeColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Icon(Icons.notifications_rounded, color: typeColor, size: 24.sp),
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        announcement['title'] ?? 'Untitled',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(100.r),
                          border: Border.all(color: statusColor.withOpacity(0.4), width: 1),
                        ),
                        child: Text(
                          status.toString().toUpperCase(),
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w800,
                            color: statusColor,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.delete_rounded, color: NeonTheme.neonRed, size: 22.sp),
                  onPressed: () async {
                    if (Get.isDialogOpen == false) {
                      Get.dialog(
                        AlertDialog(
                          backgroundColor: NeonTheme.bgCard,
                          title: Text(
                            'DELETE',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5),
                          ),
                          content: Text(
                            'Are you sure?',
                            style: TextStyle(color: NeonTheme.textSecondary),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Get.back(),
                              child: Text(
                                'CANCEL',
                                style: TextStyle(color: NeonTheme.textSecondary, fontWeight: FontWeight.w700),
                              ),
                            ),
                            TextButton(
                              onPressed: () async {
                                try {
                                  await api.announcementsApi.delete(announcement['id']);
                                  Get.back();
                                  Get.snackbar('Success', 'Deleted');
                                  _fetchAnnouncements();
                                } catch (e) {
                                  Get.snackbar('Error', 'Failed: ${e.toString()}');
                                }
                              },
                              child: Text(
                                'DELETE',
                                style: TextStyle(color: NeonTheme.neonRed, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
            if (announcement['message'] != null) ...[
              SizedBox(height: NeonTheme.spacingLG),
              Text(
                announcement['message'] ?? '',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                  color: NeonTheme.textSecondary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            if (announcement['created_at'] != null) ...[
              SizedBox(height: 12.h),
              Row(
                children: [
                  Icon(Icons.access_time_rounded, size: 14.sp, color: NeonTheme.textTertiary),
                  SizedBox(width: 6.w),
                  Text(
                    DateFormat('MMM dd, yyyy').format(DateTime.parse(announcement['created_at'])),
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: NeonTheme.textTertiary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

