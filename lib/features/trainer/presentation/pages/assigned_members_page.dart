import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';

class TrainerAssignedMembersPage extends StatefulWidget {
  const TrainerAssignedMembersPage({super.key});

  @override
  State<TrainerAssignedMembersPage> createState() => _TrainerAssignedMembersPageState();
}

class _TrainerAssignedMembersPageState extends State<TrainerAssignedMembersPage> {
  List<Map<String, dynamic>> _members = [];
  bool _loading = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchMembers();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchMembers() async {
    setState(() => _loading = true);
    try {
      final response = await api.trainerApi.getActivePT();
      List<Map<String, dynamic>> membersList = [];
      if (response is List) {
        membersList = (response as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      } else if (response is Map) {
        final data = (response as Map)['data'];
        if (data != null && data is List) {
          membersList = (data as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }
      setState(() {
        _members = membersList;
      });
    } catch (e) {
      print('❌ Error fetching assigned members: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to fetch members. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      if (mounted) {
        setState(() => _members = []);
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  List<Map<String, dynamic>> get _filteredMembers {
    if (_searchQuery.isEmpty) return _members;
    final query = _searchQuery.toLowerCase();
    return _members.where((member) {
      final name = (member['member_name'] ?? member['name'] ?? '').toString().toLowerCase();
      final goal = (member['goal'] ?? member['fitness_goal'] ?? '').toString().toLowerCase();
      return name.contains(query) || goal.contains(query);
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
          'Assigned Members',
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(NeonTheme.spacingLG),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(100.r),
                    ),
                    child: TextField(
                      controller: _searchController,
                      style: TextStyle(color: Colors.black, fontSize: 15.sp),
                      decoration: InputDecoration(
                        hintText: 'Search members...',
                        hintStyle: TextStyle(color: Colors.black54, fontSize: 15.sp),
                        prefixIcon: Icon(Icons.search_rounded, color: Colors.black),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG, vertical: NeonTheme.spacingMD),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _fetchMembers,
                    color: NeonTheme.neonGreen,
                    backgroundColor: NeonTheme.bgCard,
                    child: _filteredMembers.isEmpty
                        ? Center(
                            child: Container(
                              padding: EdgeInsets.all(NeonTheme.spacing4XL),
                              decoration: NeonTheme.modernCard(),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.people_outline_rounded, size: 64.sp, color: NeonTheme.textSecondary),
                                  SizedBox(height: NeonTheme.spacingLG),
                                  Text(
                                    _searchQuery.isEmpty
                                        ? 'No members assigned'
                                        : 'No matching members',
                                    style: TextStyle(fontSize: 16.sp, color: NeonTheme.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: EdgeInsets.fromLTRB(NeonTheme.spacingLG, 0, NeonTheme.spacingLG, NeonTheme.spacing5XL),
                            itemCount: _filteredMembers.length,
                            separatorBuilder: (_, __) => Divider(
                              height: 1,
                              color: NeonTheme.bgCardLight,
                              thickness: 1,
                            ),
                            itemBuilder: (_, int i) {
                              final member = _filteredMembers[i];
                              final name = member['member_name'] ?? member['name'] ?? 'Unknown';
                              final goal = member['goal'] ?? member['fitness_goal'] ?? 'No goal set';
                              return Container(
                                decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonBlue),
                                margin: EdgeInsets.symmetric(vertical: NeonTheme.spacingXS),
                                child: ListTile(
                                  leading: Container(
                                    width: 48.w,
                                    height: 48.w,
                                    decoration: NeonTheme.iconContainer(NeonTheme.neonGreen),
                                    child: Center(
                                      child: Text(
                                        name.toString().isNotEmpty ? name.toString()[0].toUpperCase() : '?',
                                        style: TextStyle(
                                          color: NeonTheme.neonGreen,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18.sp,
                                        ),
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    name.toString(),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16.sp,
                                      color: Colors.white,
                                    ),
                                  ),
                                  subtitle: Text(
                                    goal.toString(),
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                  trailing: Icon(
                                    Icons.chevron_right_rounded,
                                    color: NeonTheme.neonGreen,
                                  ),
                                  onTap: () {
                                    // Navigate to member details if needed
                                  },
                                ),
                              );
                            },
                          ),
                  ),
                ),
              ],
            ),
    );
  }
}


