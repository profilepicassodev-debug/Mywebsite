import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/services/api_service.dart' as api;

class NutritionistAssignedMembersPage extends StatefulWidget {
  const NutritionistAssignedMembersPage({super.key});

  @override
  State<NutritionistAssignedMembersPage> createState() => _NutritionistAssignedMembersPageState();
}

class _NutritionistAssignedMembersPageState extends State<NutritionistAssignedMembersPage> {
  List<Map<String, dynamic>> _members = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchMembers();
  }

  Future<void> _fetchMembers() async {
    setState(() => _loading = true);
    try {
      // Using nutritionist API or members API - adjust endpoint as needed
      final response = await api.membersApi.getAll(params: {'limit': '10000', 'page': '1'});
      List<Map<String, dynamic>> membersList = [];
      if (response is List) {
        membersList = (response as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      } else if (response is Map) {
        final data = response['data'];
        if (data != null && data is List) {
          membersList = (data as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }
      setState(() {
        _members = membersList;
        _loading = false;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch members');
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
          'Assigned Members',
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
          : RefreshIndicator(
              onRefresh: _fetchMembers,
              color: NeonTheme.neonGreen,
              backgroundColor: NeonTheme.bgCard,
              child: _members.isEmpty
                  ? Center(
                      child: Container(
                        padding: EdgeInsets.all(NeonTheme.spacing4XL),
                        decoration: BoxDecoration(
                          color: NeonTheme.bgCard,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.person_outline_rounded, size: 64.sp, color: NeonTheme.textSecondary),
                            SizedBox(height: NeonTheme.spacingLG),
                            Text(
                              'No assigned members',
                              style: TextStyle(fontSize: 16.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: EdgeInsets.fromLTRB(NeonTheme.spacingLG, NeonTheme.spacingLG, NeonTheme.spacingLG, NeonTheme.spacing5XL),
                      itemCount: _members.length,
                      separatorBuilder: (_, __) => Divider(height: 1, color: NeonTheme.bgCardLight),
                      itemBuilder: (_, int i) {
                        final member = _members[i];
                        final name = member['name'] ?? member['first_name'] ?? 'Unknown';
                        final focus = member['goal'] ?? member['focus'] ?? 'General';
                        final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

                        return Padding(
                          padding: EdgeInsets.only(bottom: NeonTheme.spacingMD),
                          child: PremiumListCard(
                            title: name,
                            subtitle: focus,
                            leadingIcon: Icons.person_rounded,
                            accentColor: NeonTheme.neonGreen,
                            onTap: () {
                              Get.snackbar('Info', 'Member details coming soon');
                            },
                            padding: EdgeInsets.all(NeonTheme.spacingLG),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
