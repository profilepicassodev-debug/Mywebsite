import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class CafeFollowUpsPage extends StatefulWidget {
  const CafeFollowUpsPage({super.key});

  @override
  State<CafeFollowUpsPage> createState() => _CafeFollowUpsPageState();
}

class _CafeFollowUpsPageState extends State<CafeFollowUpsPage> {
  List<Map<String, dynamic>> _followups = [];
  List<Map<String, dynamic>> _filteredFollowups = [];
  List<Map<String, dynamic>> _members = [];
  bool _loading = true;
  final TextEditingController _searchController = TextEditingController();
  bool _showCreateModal = false;
  final Map<String, dynamic> _newFollowup = {
    'member_id': '',
    'followup_type': 'cafe',
    'notes': '',
    'status': 'pending',
    'next_followup_date': '',
  };
  bool _creating = false;

  @override
  void initState() {
    super.initState();
    _fetchData();
    _searchController.addListener(() {
      _applyFilters();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchData() async {
    setState(() => _loading = true);
    try {
      final [followupsResponse, membersResponse] = await Future.wait([
        api.cafeApi.getFollowups().catchError((e) => []),
        api.membersApi.getAll(params: {'limit': '10000', 'page': '1'}).catchError((e) => []),
      ]);

      List<Map<String, dynamic>> followupsList = [];
      if (followupsResponse is List) {
        followupsList = (followupsResponse as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      } else if (followupsResponse is Map) {
        final data = (followupsResponse as Map)['data'];
        if (data != null && data is List) {
          followupsList = (data as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }

      List<Map<String, dynamic>> membersList = [];
      if (membersResponse is List) {
        membersList = (membersResponse as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      } else if (membersResponse is Map) {
        final data = (membersResponse as Map)['data'];
        if (data != null && data is List) {
          membersList = (data as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }

      setState(() {
        _followups = followupsList;
        _members = membersList;
        _applyFilters();
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch data: ${e.toString()}');
      setState(() {
        _followups = [];
        _filteredFollowups = [];
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  void _applyFilters() {
    setState(() {
      var filtered = List<Map<String, dynamic>>.from(_followups);

      if (_searchController.text.isNotEmpty) {
        final searchLower = _searchController.text.toLowerCase();
        filtered = filtered.where((followup) {
          final memberName = (followup['member_name'] ?? '').toString().toLowerCase();
          final notes = (followup['notes'] ?? '').toString().toLowerCase();
          return memberName.contains(searchLower) || notes.contains(searchLower);
        }).toList();
      }

      _filteredFollowups = filtered;
    });
  }

  Future<void> _createFollowup() async {
    if (_newFollowup['member_id']!.isEmpty || _newFollowup['notes']!.isEmpty) {
      Get.snackbar('Error', 'Please fill in all required fields');
      return;
    }

    try {
      setState(() => _creating = true);
      await api.cafeApi.createFollowup(_newFollowup);
      Get.snackbar('Success', 'Follow-up created successfully', backgroundColor: NeonTheme.neonGreen, colorText: Colors.black);
      setState(() {
        _showCreateModal = false;
        _newFollowup['member_id'] = '';
        _newFollowup['followup_type'] = 'cafe';
        _newFollowup['notes'] = '';
        _newFollowup['status'] = 'pending';
        _newFollowup['next_followup_date'] = '';
      });
      _fetchData();
    } catch (e) {
      Get.snackbar('Error', 'Failed to create follow-up: ${e.toString()}');
    } finally {
      setState(() => _creating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.white, size: 24.sp),
          onPressed: () => Get.back(),
        ),
        title: Text('Follow-ups', style: TextStyle(color: Colors.white, fontSize: 20.sp, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: Icon(Icons.add_rounded, color: Colors.white, size: 24.sp),
            onPressed: () => setState(() => _showCreateModal = true),
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
            : RefreshIndicator(
                onRefresh: _fetchData,
                color: NeonTheme.neonGreen,
                backgroundColor: NeonTheme.bgCard,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    // Search
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(20.w),
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 12.w),
                          decoration: BoxDecoration(
                            color: NeonTheme.bgCardLight,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: NeonTheme.bgCardLight),
                          ),
                          child: TextField(
                            controller: _searchController,
                            style: TextStyle(color: Colors.white, fontSize: 14.sp),
                            decoration: InputDecoration(
                              hintText: 'Search follow-ups...',
                              hintStyle: TextStyle(color: NeonTheme.textSecondary, fontSize: 14.sp),
                              prefixIcon: Icon(Icons.search, color: NeonTheme.neonBlue, size: 20.sp),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Follow-ups List
                    _filteredFollowups.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.message_rounded, size: 64.sp, color: NeonTheme.textSecondary),
                                  SizedBox(height: 16.h),
                                  Text('No follow-ups found', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: NeonTheme.textPrimary)),
                                ],
                              ),
                            ),
                          )
                        : SliverPadding(
                            padding: EdgeInsets.symmetric(horizontal: 20.w),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final followup = _filteredFollowups[index];
                                  return Padding(
                                    padding: EdgeInsets.only(bottom: 12.h),
                                    child: PremiumCard(
                                      padding: EdgeInsets.all(16.w),
                                      borderRadius: 15.0,
                                      accentColor: NeonTheme.neonBlue,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                padding: EdgeInsets.all(10.w),
                                                decoration: BoxDecoration(
                                                  color: NeonTheme.neonBlue.withOpacity(0.2),
                                                  borderRadius: BorderRadius.circular(10.r),
                                                ),
                                                child: Icon(Icons.person_rounded, color: NeonTheme.neonBlue, size: 24.sp),
                                              ),
                                              SizedBox(width: 12.w),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      followup['member_name'] ?? 'Unknown Member',
                                                      style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white),
                                                    ),
                                                    SizedBox(height: 2.h),
                                                    Text(
                                                      (followup['followup_type'] ?? 'cafe').toString().toUpperCase(),
                                                      style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Container(
                                                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                                                decoration: BoxDecoration(
                                                  color: (followup['status'] == 'completed' ? NeonTheme.neonGreen : NeonTheme.warning).withOpacity(0.3),
                                                  borderRadius: BorderRadius.circular(6.r),
                                                ),
                                                child: Text(
                                                  (followup['status'] ?? 'pending').toString().toUpperCase(),
                                                  style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: Colors.white),
                                                ),
                                              ),
                                            ],
                                          ),
                                          if (followup['member_phone'] != null) ...[
                                            SizedBox(height: 12.h),
                                            Row(
                                              children: [
                                                Icon(Icons.phone_rounded, size: 14.sp, color: NeonTheme.textSecondary),
                                                SizedBox(width: 6.w),
                                                Text(
                                                  followup['member_phone'],
                                                  style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                                                ),
                                              ],
                                            ),
                                          ],
                                          if (followup['notes'] != null && followup['notes'].toString().isNotEmpty) ...[
                                            SizedBox(height: 12.h),
                                            Text(
                                              followup['notes'],
                                              style: TextStyle(fontSize: 13.sp, color: Colors.white),
                                            ),
                                          ],
                                          if (followup['next_followup_date'] != null) ...[
                                            SizedBox(height: 12.h),
                                            Row(
                                              children: [
                                                Icon(Icons.calendar_today_rounded, size: 14.sp, color: NeonTheme.textSecondary),
                                                SizedBox(width: 6.w),
                                                Text(
                                                  'Next: ${DateFormat('MMM dd, yyyy').format(DateTime.parse(followup['next_followup_date']))}',
                                                  style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                                                ),
                                              ],
                                            ),
                                          ],
                                          if (followup['created_at'] != null) ...[
                                            SizedBox(height: 8.h),
                                            Text(
                                              'Created: ${DateFormat('MMM dd, yyyy HH:mm').format(DateTime.parse(followup['created_at']))}',
                                              style: TextStyle(fontSize: 11.sp, color: NeonTheme.textSecondary),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  );
                                },
                                childCount: _filteredFollowups.length,
                              ),
                            ),
                          ),
                  ],
                ),
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateFollowupDialog,
        backgroundColor: NeonTheme.neonGreen,
        icon: Icon(Icons.add_rounded, color: Colors.black),
        label: Text(
          'New Follow-up',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  void _showCreateFollowupDialog() {
    final notesController = TextEditingController(text: _newFollowup['notes']);
    final dateController = TextEditingController(
      text: _newFollowup['next_followup_date']!.isNotEmpty
          ? DateFormat('MMM dd, yyyy').format(DateTime.parse(_newFollowup['next_followup_date']!))
          : '',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: NeonTheme.bgCard,
        title: Text('Create Follow-up', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18.sp)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: _newFollowup['member_id']!.isEmpty ? null : _newFollowup['member_id'],
                decoration: InputDecoration(
                  labelText: 'Member *',
                  labelStyle: TextStyle(color: NeonTheme.textSecondary, fontSize: 14.sp),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
                  filled: true,
                  fillColor: NeonTheme.bgCardLight,
                ),
                style: TextStyle(color: Colors.white, fontSize: 14.sp),
                items: _members.map((member) {
                  final memberId = (member['id'] ?? member['_id']).toString();
                  final memberName = '${member['first_name'] ?? ''} ${member['last_name'] ?? ''}'.trim();
                  return DropdownMenuItem<String>(
                    value: memberId,
                    child: Text(memberName, style: TextStyle(color: Colors.white)),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _newFollowup['member_id'] = value ?? '';
                  });
                },
              ),
              SizedBox(height: 16.h),
              DropdownButtonFormField<String>(
                value: _newFollowup['followup_type'],
                decoration: InputDecoration(
                  labelText: 'Follow-up Type',
                  labelStyle: TextStyle(color: NeonTheme.textSecondary, fontSize: 14.sp),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
                  filled: true,
                  fillColor: NeonTheme.bgCardLight,
                ),
                style: TextStyle(color: Colors.white, fontSize: 14.sp),
                items: ['cafe', 'diet_plan', 'meal_compliance'].map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type.replaceAll('_', ' ').toUpperCase(), style: TextStyle(color: Colors.white)),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _newFollowup['followup_type'] = value ?? 'cafe';
                  });
                },
              ),
              SizedBox(height: 16.h),
              TextField(
                controller: notesController,
                decoration: InputDecoration(
                  labelText: 'Notes *',
                  labelStyle: TextStyle(color: NeonTheme.textSecondary, fontSize: 14.sp),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
                  filled: true,
                  fillColor: NeonTheme.bgCardLight,
                ),
                style: TextStyle(color: Colors.white, fontSize: 14.sp),
                maxLines: 4,
                onChanged: (value) {
                  setState(() {
                    _newFollowup['notes'] = value;
                  });
                },
              ),
              SizedBox(height: 16.h),
              DropdownButtonFormField<String>(
                value: _newFollowup['status'],
                decoration: InputDecoration(
                  labelText: 'Status',
                  labelStyle: TextStyle(color: NeonTheme.textSecondary, fontSize: 14.sp),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
                  filled: true,
                  fillColor: NeonTheme.bgCardLight,
                ),
                style: TextStyle(color: Colors.white, fontSize: 14.sp),
                items: ['pending', 'in_progress', 'completed'].map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(status.replaceAll('_', ' ').toUpperCase(), style: TextStyle(color: Colors.white)),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _newFollowup['status'] = value ?? 'pending';
                  });
                },
              ),
              SizedBox(height: 16.h),
              TextField(
                controller: dateController,
                decoration: InputDecoration(
                  labelText: 'Next Follow-up Date',
                  labelStyle: TextStyle(color: NeonTheme.textSecondary, fontSize: 14.sp),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
                  filled: true,
                  fillColor: NeonTheme.bgCardLight,
                  suffixIcon: Icon(Icons.calendar_today_rounded, color: NeonTheme.textSecondary),
                ),
                style: TextStyle(color: Colors.white, fontSize: 14.sp),
                readOnly: true,
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(Duration(days: 365)),
                    builder: (context, child) {
                      return Theme(
                        data: ThemeData.dark().copyWith(
                          primaryColor: NeonTheme.neonGreen,
                          colorScheme: ColorScheme.dark(primary: NeonTheme.neonGreen),
                        ),
                        child: child!,
                      );
                    },
                  );
                  if (date != null) {
                    setState(() {
                      _newFollowup['next_followup_date'] = DateFormat('yyyy-MM-dd').format(date);
                      dateController.text = DateFormat('MMM dd, yyyy').format(date);
                    });
                  }
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _showCreateModal = false;
                _newFollowup['member_id'] = '';
                _newFollowup['followup_type'] = 'cafe';
                _newFollowup['notes'] = '';
                _newFollowup['status'] = 'pending';
                _newFollowup['next_followup_date'] = '';
              });
            },
            child: Text('Cancel', style: TextStyle(color: NeonTheme.textSecondary, fontSize: 14.sp)),
          ),
          ElevatedButton(
            onPressed: _creating ? null : () {
              Navigator.pop(context);
              _createFollowup();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: NeonTheme.neonGreen,
              foregroundColor: Colors.black,
            ),
            child: Text(_creating ? 'Creating...' : 'Create', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
