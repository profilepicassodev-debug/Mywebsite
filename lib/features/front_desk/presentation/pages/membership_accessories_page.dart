import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import 'package:intl/intl.dart';

class MembershipAccessoriesPage extends StatefulWidget {
  const MembershipAccessoriesPage({super.key});

  @override
  State<MembershipAccessoriesPage> createState() => _MembershipAccessoriesPageState();
}

class _MembershipAccessoriesPageState extends State<MembershipAccessoriesPage> {
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _members = [];
  String _filter = 'eligible'; // eligible, received, all
  final _formKey = GlobalKey<FormState>();
  final _memberIdController = TextEditingController();
  final _notesController = TextEditingController();
  String _accessoryType = 't-shirt';
  DateTime? _issueDate;

  @override
  void initState() {
    super.initState();
    _fetchMembers();
  }

  @override
  void dispose() {
    _memberIdController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _fetchMembers() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching members for accessories...');
      final response = await api.ApiService().get('/front-desk/membership-accessories');
      final data = api.ApiService().handleResponse(response);
      print('✅ Membership accessories response: ${data.runtimeType}');
      
      List<Map<String, dynamic>> membersList = [];
      if (data is List) {
        membersList = (data as List).map<Map<String, dynamic>>((e) => e as Map<String, dynamic>).toList();
      } else if (data is Map) {
        final dataMap = data as Map<String, dynamic>;
        final listData = dataMap['data'];
        if (listData is List) {
          membersList = (listData as List).map<Map<String, dynamic>>((e) => e as Map<String, dynamic>).toList();
        }
      }
      
      print('✅ Parsed ${membersList.length} members');
      setState(() {
        _members = membersList;
      });
    } catch (e) {
      print('❌ Error fetching members: $e');
      Get.snackbar('Error', 'Failed to fetch members: ${e.toString()}');
    } finally {
      setState(() => _loading = false);
    }
  }

  List<Map<String, dynamic>> _getEligibleMembers() {
    final now = DateTime.now();
    return _members.where((member) {
      final joinDate = member['join_date'] != null
          ? DateTime.tryParse(member['join_date'].toString())
          : null;
      if (joinDate == null) return false;
      final oneYearAgo = DateTime(joinDate.year + 1, joinDate.month, joinDate.day);
      final hasYearlyMembership = (member['membership_type']?.toString().toLowerCase().contains('year') ?? false) ||
          member['membership_duration'] == 'yearly' ||
          member['membership_duration'] == '1_year';
      
      if (hasYearlyMembership && now.isAfter(oneYearAgo)) {
        final accessories = List<Map<String, dynamic>>.from(member['yearly_accessories'] ?? []);
        final tshirtReceived = accessories.any((a) => a['type'] == 't-shirt' && a['received'] == true);
        return !tshirtReceived;
      }
      return false;
    }).toList();
  }

  List<Map<String, dynamic>> _getFilteredMembers() {
    switch (_filter) {
      case 'eligible':
        return _getEligibleMembers();
      case 'received':
        return _members.where((m) {
          final accessories = List<Map<String, dynamic>>.from(m['yearly_accessories'] ?? []);
          return accessories.any((a) => a['received'] == true);
        }).toList();
      default:
        return _members;
    }
  }

  Future<void> _issueAccessory() async {
    if (!_formKey.currentState!.validate()) return;
    if (_issueDate == null) {
      Get.snackbar('Error', 'Please select issue date');
      return;
    }

    try {
      await api.ApiService().post(
        '/front-desk/membership-accessories',
        body: {
          'member_id': _memberIdController.text,
          'accessory_type': _accessoryType,
          'issue_date': _issueDate!.toIso8601String().split('T')[0],
          'notes': _notesController.text,
        },
      );
      Get.snackbar('Success', 'Accessory issued successfully!', backgroundColor: NeonTheme.neonGreen, colorText: Colors.white);
      setState(() {
        _showForm = false;
        _memberIdController.clear();
        _notesController.clear();
        _issueDate = null;
      });
      _fetchMembers();
    } catch (e) {
      Get.snackbar('Error', 'Failed to issue accessory: ${e.toString()}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredMembers = _getFilteredMembers();
    final eligibleCount = _getEligibleMembers().length;

    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => setState(() => _showForm = !_showForm),
        backgroundColor: NeonTheme.neonOrange,
        icon: Icon(_showForm ? Icons.close_rounded : Icons.add_rounded, color: Colors.black),
        label: Text(
          _showForm ? 'Close Form' : 'Issue Accessory',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonOrange))
            : RefreshIndicator(
                onRefresh: _fetchMembers,
                color: NeonTheme.neonOrange,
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
                                color: NeonTheme.neonOrange.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.card_giftcard_rounded,
                                color: NeonTheme.neonOrange,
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
                                    'MEMBERSHIP ACCESSORIES',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage yearly accessories',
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
                    // Stats Card
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: PremiumStatCard(
                          title: 'Eligible Members',
                          value: '$eligibleCount',
                          icon: Icons.card_giftcard_rounded,
                          accentColor: NeonTheme.neonOrange,
                        ),
                      ),
                    ),
                    // Filter Tabs
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildFilterTab('eligible', 'Eligible'),
                              SizedBox(width: 8.w),
                              _buildFilterTab('received', 'Received'),
                              SizedBox(width: 8.w),
                              _buildFilterTab('all', 'All'),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Form
                    if (_showForm)
                      SliverToBoxAdapter(
                        child: Container(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                          child: PremiumCard(
                            padding: EdgeInsets.all(20.w),
                            borderRadius: 20.0,
                            accentColor: NeonTheme.neonOrange,
                            enableGlow: true,
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Issue Accessory', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                              SizedBox(height: 20.h),
                              _buildFormField(
                                controller: _memberIdController,
                                label: 'Member ID *',
                                icon: Icons.person_rounded,
                                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                              ),
                              SizedBox(height: 16.h),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 12.w),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.95),
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                                child: DropdownButtonFormField<String>(
                                  value: _accessoryType,
                                  decoration: InputDecoration(
                                    labelText: 'Accessory Type',
                                    labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                    border: InputBorder.none,
                                    prefixIcon: Icon(Icons.card_giftcard_rounded, color: NeonTheme.textSecondary),
                                  ),
                                  dropdownColor: Colors.white,
                                  style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                                  items: const [
                                    DropdownMenuItem(value: 't-shirt', child: Text('T-Shirt')),
                                    DropdownMenuItem(value: 'bag', child: Text('Bag')),
                                    DropdownMenuItem(value: 'water_bottle', child: Text('Water Bottle')),
                                  ],
                                  onChanged: (value) => setState(() => _accessoryType = value ?? 't-shirt'),
                                ),
                              ),
                              SizedBox(height: 16.h),
                              GestureDetector(
                                onTap: () async {
                                  final date = await showDatePicker(
                                    context: context,
                                    initialDate: DateTime.now(),
                                    firstDate: DateTime.now().subtract(const Duration(days: 365)),
                                    lastDate: DateTime.now(),
                                    builder: (context, child) {
                                      return Theme(
                                        data: Theme.of(context).copyWith(
                                          colorScheme: ColorScheme.dark(
                                            primary: NeonTheme.neonOrange,
                                            surface: NeonTheme.bgCard,
                                          ),
                                        ),
                                        child: child!,
                                      );
                                    },
                                  );
                                  if (date != null) {
                                    setState(() => _issueDate = date);
                                  }
                                },
                                child: Container(
                                  padding: EdgeInsets.all(16.w),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.95),
                                    borderRadius: BorderRadius.circular(16.r),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.calendar_today_rounded, color: NeonTheme.textSecondary),
                                      SizedBox(width: 12.w),
                                      Text(
                                        _issueDate != null
                                            ? DateFormat('yyyy-MM-dd').format(_issueDate!)
                                            : 'Select Issue Date *',
                                        style: TextStyle(
                                          color: _issueDate != null ? NeonTheme.textPrimary : NeonTheme.textSecondary,
                                          fontSize: 15.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 16.h),
                              _buildFormField(
                                controller: _notesController,
                                label: 'Notes',
                                icon: Icons.note_rounded,
                                maxLines: 3,
                              ),
                              SizedBox(height: 20.h),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: _issueAccessory,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: NeonTheme.neonOrange,
                                        foregroundColor: Colors.white,
                                        padding: EdgeInsets.symmetric(vertical: 14.h),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                                      ),
                                      child: Text('Issue', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () => setState(() => _showForm = false),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: NeonTheme.bgCardLight,
                                        foregroundColor: Colors.white,
                                        padding: EdgeInsets.symmetric(vertical: 14.h),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                                      ),
                                      child: Text('Cancel', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                        ),
                      ),
                    // Section Header
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                        child: Text(
                          'Members',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    // Members List
                    filteredMembers.isEmpty
                        ? SliverToBoxAdapter(
                            child: Container(
                              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                              child: PremiumCard(
                                padding: EdgeInsets.all(40.w),
                                borderRadius: 20.0,
                                accentColor: NeonTheme.neonOrange,
                                child: Column(
                                  children: [
                                    Icon(Icons.card_giftcard_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                    SizedBox(height: 20.h),
                                    Text(
                                      'No members found',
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
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                return Padding(
                                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                  child: _buildMemberCard(filteredMembers[index]),
                                );
                              },
                              childCount: filteredMembers.length,
                            ),
                          ),
                    // Bottom padding for FAB
                    SliverToBoxAdapter(child: SizedBox(height: 80.h)                          ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildFilterTab(String filter, String label) {
    final isSelected = _filter == filter;
    return GestureDetector(
      onTap: () => setState(() => _filter = filter),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isSelected ? NeonTheme.neonOrange : NeonTheme.bgCard,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? NeonTheme.neonOrange : NeonTheme.bgCardLight,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            color: isSelected ? Colors.black : Colors.white,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: validator,
        style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: NeonTheme.textSecondary),
          prefixIcon: Icon(icon, color: NeonTheme.textSecondary),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16.r),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white.withOpacity(0.95),
        ),
      ),
    );
  }

  Widget _buildMemberCard(Map<String, dynamic> member) {
    final name = member['name'] ?? 'Unknown';
    final memberId = member['member_id'] ?? member['id'] ?? 'N/A';
    final accessories = List<Map<String, dynamic>>.from(member['yearly_accessories'] ?? []);
    final hasTshirt = accessories.any((a) => a['type'] == 't-shirt' && a['received'] == true);

    // Get initials for avatar
    final initials = name.isNotEmpty
        ? name.split(' ').map((n) => n.isNotEmpty ? n[0].toUpperCase() : '').take(2).join()
        : '?';

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: hasTshirt ? NeonTheme.neonGreen.withOpacity(0.2) : NeonTheme.neonOrange.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56.w,
                height: 56.w,
                decoration: BoxDecoration(
                  color: NeonTheme.neonOrange.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(28.r),
                  border: Border.all(color: NeonTheme.neonOrange.withOpacity(0.3), width: 2),
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: NeonTheme.neonOrange,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                    SizedBox(height: 4.h),
                    Text('ID: $memberId', style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary)),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: hasTshirt ? NeonTheme.neonGreen.withOpacity(0.15) : NeonTheme.neonOrange.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  hasTshirt ? 'Received' : 'Eligible',
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                    color: hasTshirt ? NeonTheme.neonGreen : NeonTheme.neonOrange,
                  ),
                ),
              ),
            ],
          ),
          if (accessories.isNotEmpty) ...[
            SizedBox(height: 16.h),
            Container(height: 1, color: NeonTheme.bgCardLight),
            SizedBox(height: 16.h),
            ...accessories.map((accessory) => Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: Row(
                    children: [
                      Icon(
                        accessory['received'] == true ? Icons.check_circle_rounded : Icons.circle_outlined,
                        color: accessory['received'] == true ? NeonTheme.neonGreen : NeonTheme.textSecondary,
                        size: 20.sp,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              accessory['type']?.toString().replaceAll('_', ' ').toUpperCase() ?? 'N/A',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: accessory['received'] == true ? NeonTheme.neonGreen : Colors.white,
                                decoration: accessory['received'] == true ? TextDecoration.lineThrough : null,
                              ),
                            ),
                            if (accessory['issue_date'] != null) ...[
                              SizedBox(height: 2.h),
                              Text(
                                'Issued: ${accessory['issue_date']}',
                                style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ],
      ),
    );
  }
}
