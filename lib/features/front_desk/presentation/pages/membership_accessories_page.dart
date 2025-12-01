import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

class MembershipAccessoriesPage extends StatefulWidget {
  const MembershipAccessoriesPage({super.key});

  @override
  State<MembershipAccessoriesPage> createState() => _MembershipAccessoriesPageState();
}

class _MembershipAccessoriesPageState extends State<MembershipAccessoriesPage> {
  final ApiService _apiService = ApiService();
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

  Future<void> _fetchMembers() async {
    setState(() => _loading = true);
    try {
      final response = await _apiService.get('/front-desk/membership-accessories');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _members = List<Map<String, dynamic>>.from(
            data['data'] ?? data ?? [],
          );
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch members');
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
      final response = await _apiService.post(
        '/front-desk/membership-accessories',
        body: {
          'member_id': _memberIdController.text,
          'accessory_type': _accessoryType,
          'issue_date': _issueDate!.toIso8601String().split('T')[0],
          'notes': _notesController.text,
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Accessory issued successfully');
        setState(() {
          _showForm = false;
          _memberIdController.clear();
          _notesController.clear();
          _issueDate = null;
        });
        _fetchMembers();
      } else {
        Get.snackbar('Error', 'Failed to issue accessory');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to issue accessory');
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredMembers = _getFilteredMembers();
    final eligibleCount = _getEligibleMembers().length;

    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Membership Accessories',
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
            onPressed: () => setState(() => _showForm = !_showForm),
          ),
        ],
      ),
      body: _loading
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats
                  StatCard(
                    title: 'Eligible Members',
                    value: '$eligibleCount',
                    icon: Icons.card_giftcard,
                    color: AppTheme.warning,
                  ),
                  SizedBox(height: 24.h),

                  // Filter Tabs
                  SingleChildScrollView(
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
                  SizedBox(height: 24.h),

                  // Form
                  if (_showForm)
                    GlassCard.strong(
                      padding: EdgeInsets.all(20.w),
                      margin: EdgeInsets.only(bottom: 16.h),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Issue Accessory',
                              style: AppTheme.titleLarge.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            GlassTextField(
                              label: 'Member ID *',
                              controller: _memberIdController,
                              hintText: 'Enter member ID',
                              prefixIcon: Icons.person,
                            ),
                            SizedBox(height: 16.h),
                            DropdownButtonFormField<String>(
                              value: _accessoryType,
                              decoration: InputDecoration(
                                labelText: 'Accessory Type',
                                prefixIcon: Icon(Icons.card_giftcard),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              items: [
                                DropdownMenuItem(value: 't-shirt', child: Text('T-Shirt')),
                                DropdownMenuItem(value: 'bag', child: Text('Bag')),
                                DropdownMenuItem(value: 'water_bottle', child: Text('Water Bottle')),
                              ],
                              onChanged: (value) => setState(() => _accessoryType = value ?? 't-shirt'),
                            ),
                            SizedBox(height: 16.h),
                            GestureDetector(
                              onTap: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime.now().subtract(Duration(days: 365)),
                                  lastDate: DateTime.now(),
                                );
                                if (date != null) {
                                  setState(() => _issueDate = date);
                                }
                              },
                              child: GlassTextField(
                                label: 'Issue Date *',
                                controller: TextEditingController(
                                  text: _issueDate != null
                                      ? DateFormat('yyyy-MM-dd').format(_issueDate!)
                                      : '',
                                ),
                                hintText: 'Select date',
                                prefixIcon: Icons.calendar_today,
                                enabled: false,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Notes',
                              controller: _notesController,
                              hintText: 'Additional notes',
                              prefixIcon: Icons.note,
                              maxLines: 3,
                            ),
                            SizedBox(height: 20.h),
                            Row(
                              children: [
                                Expanded(
                                  child: GlassButton.primary(
                                    label: 'Issue',
                                    onPressed: _issueAccessory,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: GlassButton.secondary(
                                    label: 'Cancel',
                                    onPressed: () => setState(() => _showForm = false),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Members List
                  Text(
                    'Members',
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (filteredMembers.isEmpty)
                    GlassCard.strong(
                      padding: EdgeInsets.all(40.w),
                      child: Column(
                        children: [
                          Icon(Icons.card_giftcard, size: 64.sp, color: AppTheme.mediumGray),
                          SizedBox(height: 16.h),
                          Text(
                            'No members found',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.darkGray,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...filteredMembers.map((member) => _buildMemberCard(member)),
                ],
              ),
            ),
    );
  }

  Widget _buildFilterTab(String filter, String label) {
    final isSelected = _filter == filter;
    return GestureDetector(
      onTap: () => setState(() => _filter = filter),
      child: GlassCard(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Text(
          label,
          style: AppTheme.labelLarge.copyWith(
            color: isSelected ? AppTheme.primaryBlue : AppTheme.darkGray,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            fontSize: 14.sp,
          ),
        ),
      ),
    );
  }

  Widget _buildMemberCard(Map<String, dynamic> member) {
    final accessories = List<Map<String, dynamic>>.from(member['yearly_accessories'] ?? []);
    final hasTshirt = accessories.any((a) => a['type'] == 't-shirt' && a['received'] == true);

    return GlassCard.strong(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.warning.withValues(alpha: 0.3),
                      AppTheme.warning.withValues(alpha: 0.1),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.card_giftcard, color: AppTheme.warning, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member['name'] ?? 'Unknown',
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'ID: ${member['member_id'] ?? member['id'] ?? 'N/A'}',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.darkGray,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              GlassBadge(
                label: hasTshirt ? 'Received' : 'Eligible',
                variant: hasTshirt ? BadgeVariant.success : BadgeVariant.warning,
              ),
            ],
          ),
          if (accessories.isNotEmpty) ...[
            SizedBox(height: 12.h),
            Divider(),
            SizedBox(height: 12.h),
            ...accessories.map((accessory) => Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: Row(
                    children: [
                      Icon(
                        accessory['received'] == true ? Icons.check_circle : Icons.circle_outlined,
                        color: accessory['received'] == true ? AppTheme.success : AppTheme.mediumGray,
                        size: 20.sp,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        '${accessory['type'] ?? 'N/A'} - ${accessory['issue_date'] ?? 'N/A'}',
                        style: AppTheme.bodyMedium.copyWith(
                          fontSize: 13.sp,
                          decoration: accessory['received'] == true ? TextDecoration.lineThrough : null,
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

  @override
  void dispose() {
    _memberIdController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}

