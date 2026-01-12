import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class BCChecklistPage extends StatefulWidget {
  const BCChecklistPage({super.key});

  @override
  State<BCChecklistPage> createState() => _BCChecklistPageState();
}

class _BCChecklistPageState extends State<BCChecklistPage> {
  List<Map<String, dynamic>> _sessions = [];
  List<Map<String, dynamic>> _filteredSessions = [];
  List<Map<String, dynamic>> _members = [];
  String? _selectedSessionId;
  List<Map<String, dynamic>> _checklist = [];
  bool _loading = true;
  final TextEditingController _searchController = TextEditingController();
  String _membershipFilter = 'all'; // 'all', 'gold', 'silver'

  final List<Map<String, dynamic>> _defaultChecklist = [
    {'id': 'preparation', 'label': 'Preparation & Setup', 'completed': false},
    {'id': 'bc_machine', 'label': 'BC Machine Analysis', 'completed': false},
    {'id': 'body_measurements', 'label': 'Body Measurements', 'completed': false},
    {'id': 'consultation', 'label': 'Initial Consultation', 'completed': false},
    {'id': 'diet_analysis', 'label': 'Diet Analysis', 'completed': false},
    {'id': 'goal_setting', 'label': 'Goal Setting', 'completed': false},
    {'id': 'plan_creation', 'label': 'Nutrition Plan Creation', 'completed': false},
    {'id': 'documentation', 'label': 'Documentation & Notes', 'completed': false},
    {'id': 'follow_up', 'label': 'Follow-up Scheduled', 'completed': false},
  ];

  @override
  void initState() {
    super.initState();
    _fetchSessions();
    _searchController.addListener(() {
      _applyFilters();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    setState(() {
      var filtered = List<Map<String, dynamic>>.from(_sessions);

      // Apply search filter
      if (_searchController.text.isNotEmpty) {
        final searchLower = _searchController.text.toLowerCase();
        filtered = filtered.where((session) {
          final memberName = (session['member_name'] ?? '').toString().toLowerCase();
          final memberPhone = (session['member_phone'] ?? '').toString();
          final memberEmail = (session['member_email'] ?? '').toString().toLowerCase();
          return memberName.contains(searchLower) ||
              memberPhone.contains(_searchController.text) ||
              memberEmail.contains(searchLower);
        }).toList();
      }

      // Apply membership filter
      if (_membershipFilter != 'all') {
        filtered = filtered.where((session) {
          return (session['membership_type'] ?? 'silver').toString().toLowerCase() == _membershipFilter.toLowerCase();
        }).toList();
      }

      _filteredSessions = filtered;
    });
  }

  Future<void> _fetchSessions() async {
    setState(() => _loading = true);
    try {
      final sessionsResponse = await api.nutritionistApi.getBCCounselling();
      List<Map<String, dynamic>> sessionsList = [];
      if (sessionsResponse is List) {
        sessionsList = (sessionsResponse as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      } else if (sessionsResponse is Map) {
        final data = (sessionsResponse as Map)['data'];
        if (data != null && data is List) {
          sessionsList = (data as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }

      // Fetch members for enrichment
      try {
        final membersResponse = await api.membersApi.getAll(params: {'limit': '5000', 'page': '1'});
        List<Map<String, dynamic>> membersList = [];
        if (membersResponse is List) {
          membersList = (membersResponse as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        } else if (membersResponse is Map) {
          final data = membersResponse['data'];
          if (data != null && data is List) {
            membersList = (data as List).map((item) {
              if (item is Map<String, dynamic>) return item;
              return <String, dynamic>{};
            }).where((item) => item.isNotEmpty).toList();
          }
        }
        _members = membersList;
      } catch (e) {
        print('⚠️ Could not fetch members: $e');
      }

      // Enrich sessions with member data
      sessionsList = sessionsList.map((session) {
        final member = _members.firstWhere(
          (m) => (m['id'] ?? m['_id']) == session['member_id'],
          orElse: () => <String, dynamic>{},
        );
        return {
          ...session,
          'member_name': member.isNotEmpty ? '${member['first_name'] ?? ''} ${member['last_name'] ?? ''}'.trim() : 'Unknown',
          'member_phone': member['phone'] ?? '',
          'member_email': member['email'] ?? '',
          'membership_type': member['membership_type'] ?? 'silver',
        };
      }).toList();

      setState(() {
        _sessions = sessionsList;
        _applyFilters();
        if (_selectedSessionId != null && _sessions.any((s) => (s['id'] ?? s['_id']) == _selectedSessionId)) {
          _loadChecklist(_selectedSessionId!);
        }
      });
    } catch (e) {
      print('❌ Error fetching BC sessions: $e');
      Get.snackbar('Error', 'Failed to fetch BC sessions: ${e.toString()}');
      setState(() => _sessions = []);
    } finally {
      setState(() => _loading = false);
    }
  }

  void _loadChecklist(String sessionId) {
    final session = _sessions.firstWhere(
      (s) => (s['id'] ?? s['_id']) == sessionId,
      orElse: () => <String, dynamic>{},
    );
    if (session.isNotEmpty) {
      final sessionChecklist = session['checklist'];
      setState(() {
        _checklist = sessionChecklist != null && sessionChecklist is List
            ? List<Map<String, dynamic>>.from(sessionChecklist)
            : List<Map<String, dynamic>>.from(_defaultChecklist.map((item) => Map<String, dynamic>.from(item)));
      });
    }
  }

  Future<void> _toggleChecklistItem(String itemId) async {
    if (_selectedSessionId == null) return;

    try {
      final updatedChecklist = _checklist.map((item) {
        if (item['id'] == itemId) {
          return {
            ...item,
            'completed': !(item['completed'] ?? false),
            'completed_by': !(item['completed'] ?? false) ? 'Nutritionist' : null,
            'completed_at': !(item['completed'] ?? false) ? DateTime.now().toIso8601String() : null,
          };
        }
        return item;
      }).toList();

      setState(() => _checklist = updatedChecklist);

      await api.nutritionistApi.updateBCCounselling(_selectedSessionId!, {'checklist': updatedChecklist});

      Get.snackbar('Success', 'Checklist updated', backgroundColor: NeonTheme.neonGreen, colorText: Colors.black);
      _fetchSessions();
    } catch (e) {
      print('❌ Error updating checklist: $e');
      Get.snackbar('Error', 'Failed to update checklist: ${e.toString()}');
    }
  }

  double _getCompletionPercentage() {
    if (_checklist.isEmpty) return 0.0;
    final completed = _checklist.where((item) => item['completed'] == true).length;
    return (completed / _checklist.length) * 100;
  }

  Map<String, dynamic>? get _selectedSession => _sessions.firstWhere(
        (s) => (s['id'] ?? s['_id']) == _selectedSessionId,
        orElse: () => <String, dynamic>{},
      );

  Widget _buildFilterButton(String label, String value) {
    final isSelected = _membershipFilter == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _membershipFilter = value;
          _applyFilters();
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w),
        decoration: BoxDecoration(
          color: isSelected
              ? (value == 'gold' ? Colors.amber : value == 'silver' ? Colors.grey : NeonTheme.neonBlue).withOpacity(0.3)
              : NeonTheme.bgCardLight,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: isSelected
                ? (value == 'gold' ? Colors.amber : value == 'silver' ? Colors.grey : NeonTheme.neonBlue)
                : Colors.transparent,
            width: 2,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : NeonTheme.textSecondary,
            ),
          ),
        ),
      ),
    );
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
        title: Text('BC Checklist', style: TextStyle(color: Colors.white, fontSize: 20.sp, fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
            : RefreshIndicator(
                onRefresh: _fetchSessions,
                color: NeonTheme.neonGreen,
                backgroundColor: NeonTheme.bgCard,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Sessions List
                    Expanded(
                      flex: 1,
                      child: Container(
                        decoration: BoxDecoration(
                          color: NeonTheme.bgCard,
                          border: Border(right: BorderSide(color: NeonTheme.bgCardLight, width: 1)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.all(16.w),
                              child: Text('BC Sessions', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                            ),
                            // Search and Filters
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              child: Column(
                                children: [
                                  Container(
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
                                        hintText: 'Search member...',
                                        hintStyle: TextStyle(color: NeonTheme.textSecondary, fontSize: 14.sp),
                                        prefixIcon: Icon(Icons.search, color: NeonTheme.neonBlue, size: 20.sp),
                                        border: InputBorder.none,
                                        contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 8.h),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildFilterButton('All', 'all'),
                                      ),
                                      SizedBox(width: 8.w),
                                      Expanded(
                                        child: _buildFilterButton('Gold', 'gold'),
                                      ),
                                      SizedBox(width: 8.w),
                                      Expanded(
                                        child: _buildFilterButton('Silver', 'silver'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Expanded(
                              child: _filteredSessions.isEmpty
                                  ? Center(child: Text('No BC sessions found', style: TextStyle(color: NeonTheme.textSecondary, fontSize: 14.sp)))
                                  : ListView.builder(
                                      itemCount: _filteredSessions.length,
                                      itemBuilder: (context, index) {
                                        final session = _filteredSessions[index];
                                        final sessionId = session['id'] ?? session['_id'];
                                        final isSelected = _selectedSessionId == sessionId;
                                        final sessionChecklist = session['checklist'] ?? _defaultChecklist;
                                        final completed = (sessionChecklist as List).where((item) => item['completed'] == true).length;
                                        final completion = sessionChecklist.isNotEmpty ? (completed / sessionChecklist.length * 100).round() : 0;

                                        return InkWell(
                                          onTap: () {
                                            setState(() {
                                              _selectedSessionId = sessionId.toString();
                                              _loadChecklist(sessionId.toString());
                                            });
                                          },
                                          child: Container(
                                            margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                                            padding: EdgeInsets.all(12.w),
                                            decoration: BoxDecoration(
                                              color: isSelected ? NeonTheme.neonBlue.withOpacity(0.2) : NeonTheme.bgCardLight,
                                              borderRadius: BorderRadius.circular(12.r),
                                              border: Border.all(color: isSelected ? NeonTheme.neonBlue : Colors.transparent, width: 2),
                                            ),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        session['member_name'] ?? 'Unknown',
                                                        style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: Colors.white),
                                                        maxLines: 1,
                                                        overflow: TextOverflow.ellipsis,
                                                      ),
                                                    ),
                                                    Row(
                                                      children: [
                                                        Container(
                                                          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                                                          decoration: BoxDecoration(
                                                            color: (session['membership_type'] ?? 'silver').toString().toLowerCase() == 'gold'
                                                                ? Colors.amber.withOpacity(0.3)
                                                                : Colors.grey.withOpacity(0.3),
                                                            borderRadius: BorderRadius.circular(6.r),
                                                          ),
                                                          child: Text(
                                                            (session['membership_type'] ?? 'silver').toString().toUpperCase() == 'GOLD' ? 'Gold' : 'Silver',
                                                            style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold, color: Colors.white),
                                                          ),
                                                        ),
                                                        SizedBox(width: 4.w),
                                                        Container(
                                                          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                                                          decoration: BoxDecoration(
                                                            color: completion == 100 ? NeonTheme.neonGreen.withOpacity(0.2) : NeonTheme.warning.withOpacity(0.2),
                                                            borderRadius: BorderRadius.circular(8.r),
                                                          ),
                                                          child: Text(
                                                            '$completion%',
                                                            style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: completion == 100 ? NeonTheme.neonGreen : NeonTheme.warning),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                                if (session['follow_up_date'] != null) ...[
                                                  SizedBox(height: 4.h),
                                                  Row(
                                                    children: [
                                                      Icon(Icons.calendar_today_rounded, size: 12.sp, color: NeonTheme.textSecondary),
                                                      SizedBox(width: 4.w),
                                                      Text(
                                                        DateFormat('MMM dd, yyyy').format(DateTime.parse(session['follow_up_date'])),
                                                        style: TextStyle(fontSize: 11.sp, color: NeonTheme.textSecondary),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Checklist
                    Expanded(
                      flex: 2,
                      child: _selectedSessionId == null
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.checklist_rounded, size: 64.sp, color: NeonTheme.textSecondary),
                                  SizedBox(height: 16.h),
                                  Text('Select a BC session', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: NeonTheme.textPrimary)),
                                  SizedBox(height: 8.h),
                                  Text('to view checklist', style: TextStyle(fontSize: 14.sp, color: NeonTheme.textSecondary)),
                                ],
                              ),
                            )
                          : Padding(
                              padding: EdgeInsets.all(16.w),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              _selectedSession?['member_name'] ?? 'BC Session Checklist',
                                              style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
                                            ),
                                            if (_selectedSession?['member_phone'] != null) ...[
                                              SizedBox(height: 4.h),
                                              Text('Phone: ${_selectedSession?['member_phone']}', style: TextStyle(fontSize: 14.sp, color: NeonTheme.textSecondary)),
                                            ],
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: EdgeInsets.all(16.w),
                                        decoration: BoxDecoration(
                                          color: NeonTheme.neonBlue.withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(12.r),
                                        ),
                                        child: Column(
                                          children: [
                                            Text(
                                              '${_getCompletionPercentage().toInt()}%',
                                              style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.bold, color: NeonTheme.neonBlue),
                                            ),
                                            Text('Complete', style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 24.h),
                                  Expanded(
                                    child: ListView.builder(
                                      itemCount: _checklist.length,
                                      itemBuilder: (context, index) {
                                        final item = _checklist[index];
                                        final isCompleted = item['completed'] == true;
                                        return Padding(
                                          padding: EdgeInsets.only(bottom: 12.h),
                                          child: InkWell(
                                            onTap: () => _toggleChecklistItem(item['id']),
                                            child: PremiumCard(
                                              padding: EdgeInsets.all(16.w),
                                              borderRadius: 16.0,
                                              accentColor: isCompleted ? NeonTheme.neonGreen : NeonTheme.neonBlue,
                                              child: Row(
                                                children: [
                                                  Icon(
                                                    isCompleted ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                                                    color: isCompleted ? NeonTheme.neonGreen : NeonTheme.textSecondary,
                                                    size: 24.sp,
                                                  ),
                                                  SizedBox(width: 12.w),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          item['label'] ?? '',
                                                          style: TextStyle(
                                                            fontSize: 15.sp,
                                                            fontWeight: FontWeight.bold,
                                                            color: Colors.white,
                                                            decoration: isCompleted ? TextDecoration.lineThrough : null,
                                                          ),
                                                        ),
                                                        if (isCompleted && item['completed_at'] != null) ...[
                                                          SizedBox(height: 4.h),
                                                          Text(
                                                            'Completed ${DateFormat('MMM dd, yyyy HH:mm').format(DateTime.parse(item['completed_at']))}',
                                                            style: TextStyle(fontSize: 11.sp, color: NeonTheme.textSecondary),
                                                          ),
                                                        ],
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}