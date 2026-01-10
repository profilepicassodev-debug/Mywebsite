import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class DailyFollowUp {
  final String id;
  final String memberId;
  final String memberName;
  final String phone;
  final String followUpType;
  final DateTime followUpDate;
  final String status;
  final String notes;
  final String assignedTo;

  DailyFollowUp copyWith({
    String? id,
    String? memberId,
    String? memberName,
    String? phone,
    String? followUpType,
    DateTime? followUpDate,
    String? status,
    String? notes,
    String? assignedTo,
  }) {
    return DailyFollowUp(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      memberName: memberName ?? this.memberName,
      phone: phone ?? this.phone,
      followUpType: followUpType ?? this.followUpType,
      followUpDate: followUpDate ?? this.followUpDate,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      assignedTo: assignedTo ?? this.assignedTo,
    );
  }

  DailyFollowUp({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.phone,
    required this.followUpType,
    required this.followUpDate,
    this.status = 'Pending',
    this.notes = '',
    required this.assignedTo,
  });
}

class DailyFollowUpsPage extends StatefulWidget {
  const DailyFollowUpsPage({Key? key}) : super(key: key);

  @override
  _DailyFollowUpsPageState createState() => _DailyFollowUpsPageState();
}

class _DailyFollowUpsPageState extends State<DailyFollowUpsPage> {
  List<DailyFollowUp> _followUps = <DailyFollowUp>[];
  bool _loading = true;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _searchController = TextEditingController();
  String _filterStatus = 'All';
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _fetchFollowUps();
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchFollowUps() async {
    setState(() => _loading = true);
    try {
      final response = await api.backOfficeApi.getDailyFollowUps(params: {
        'date': DateFormat('yyyy-MM-dd').format(_selectedDate),
      });
      List<Map<String, dynamic>> followUpsList = [];
      if (response is List) {
        followUpsList = (response as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      } else if (response is Map) {
        final data = (response as Map)['data'];
        if (data != null && data is List) {
          followUpsList = (data as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }
      setState(() {
        _followUps = followUpsList.map((item) => DailyFollowUp(
          id: item['id']?.toString() ?? item['_id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
          memberId: item['member_id']?.toString() ?? '',
          memberName: item['member_name']?.toString() ?? 'Unknown',
          phone: item['phone']?.toString() ?? item['member_phone']?.toString() ?? '',
          followUpType: item['follow_up_type']?.toString() ?? item['type']?.toString() ?? 'General Follow-up',
          followUpDate: item['follow_up_date'] != null
              ? DateTime.tryParse(item['follow_up_date'].toString()) ?? DateTime.now()
              : (item['date'] != null
                  ? DateTime.tryParse(item['date'].toString()) ?? DateTime.now()
                  : DateTime.now()),
          status: item['status']?.toString() ?? 'Pending',
          notes: item['notes']?.toString() ?? item['remarks']?.toString() ?? '',
          assignedTo: item['assigned_to']?.toString() ?? item['assignedTo']?.toString() ?? 'N/A',
        )).toList();
      });
    } catch (e) {
      print('❌ Error fetching follow-ups: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to fetch follow-ups. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      if (mounted) {
        setState(() => _followUps = []);
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _createFollowUp(DailyFollowUp followUp) async {
    try {
      final apiService = api.ApiService();
      final response = await apiService.post(
        '/back-office/daily-followup-report',
        body: {
          'member_id': followUp.memberId,
          'date': DateFormat('yyyy-MM-dd').format(followUp.followUpDate),
          'calling_time': DateFormat('HH:mm').format(followUp.followUpDate),
          'remarks': followUp.notes,
          'outcome': followUp.status.toLowerCase(),
        },
      );
      final result = apiService.handleResponse(response);
      if (result['success'] != false) {
        Get.snackbar('Success', 'Follow-up created', backgroundColor: NeonTheme.bgCard, colorText: Colors.white);
        _fetchFollowUps();
      } else {
        Get.snackbar('Error', 'Failed to create follow-up');
      }
    } catch (e) {
      print('❌ Error creating follow-up: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to create follow-up. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
    }
  }

  Future<void> _updateFollowUp(DailyFollowUp followUp) async {
    try {
      final apiService = api.ApiService();
      final response = await apiService.patch(
        '/back-office/daily-followup-report/${followUp.id}',
        body: {
          'member_id': followUp.memberId,
          'date': DateFormat('yyyy-MM-dd').format(followUp.followUpDate),
          'calling_time': DateFormat('HH:mm').format(followUp.followUpDate),
          'remarks': followUp.notes,
          'outcome': followUp.status.toLowerCase(),
        },
      );
      final result = apiService.handleResponse(response);
      if (result['success'] != false) {
        Get.snackbar('Success', 'Follow-up updated', backgroundColor: NeonTheme.bgCard, colorText: Colors.white);
        _fetchFollowUps();
      } else {
        Get.snackbar('Error', 'Failed to update follow-up');
      }
    } catch (e) {
      print('❌ Error updating follow-up: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to update follow-up. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredFollowUps = _followUps.where((followUp) {
      final matchesSearch = followUp.memberName
              .toLowerCase()
              .contains(_searchController.text.toLowerCase()) ||
          followUp.phone.contains(_searchController.text) ||
          followUp.memberId.contains(_searchController.text);
      final matchesStatus =
          _filterStatus == 'All' || followUp.status == _filterStatus;
      final matchesDate = followUp.followUpDate.year == _selectedDate.year &&
          followUp.followUpDate.month == _selectedDate.month &&
          followUp.followUpDate.day == _selectedDate.day;

      return matchesSearch && matchesStatus && matchesDate;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text(
          'Daily Follow-ups',
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.add_rounded, color: NeonTheme.neonGreen),
            onPressed: _showAddFollowUpDialog,
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
          : Column(
              children: [
                _buildFilterBar(),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _fetchFollowUps,
                    color: NeonTheme.neonGreen,
                    backgroundColor: NeonTheme.bgCard,
                    child: filteredFollowUps.isEmpty
                        ? Center(
                            child: Container(
                              padding: EdgeInsets.all(NeonTheme.spacing4XL),
                              decoration: NeonTheme.modernCard(),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.phone_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                                  SizedBox(height: NeonTheme.spacingLG),
                                  Text(
                                    'No follow-ups found',
                                    style: TextStyle(fontSize: 16.sp, color: NeonTheme.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: EdgeInsets.all(NeonTheme.spacingLG),
                            itemCount: filteredFollowUps.length,
                            itemBuilder: (context, index) {
                              final followUp = filteredFollowUps[index];
                              return _buildFollowUpCard(followUp);
                            },
                          ),
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddFollowUpDialog,
        backgroundColor: NeonTheme.neonGreen,
        foregroundColor: Colors.black,
        icon: Icon(Icons.add_rounded),
        label: Text('Add Follow-up', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      margin: EdgeInsets.all(NeonTheme.spacingLG),
      padding: EdgeInsets.all(NeonTheme.spacingLG),
      decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonBlue),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(100.r),
            ),
            child: TextField(
              controller: _searchController,
              style: TextStyle(color: Colors.black, fontSize: 15.sp),
              decoration: InputDecoration(
                hintText: 'Search...',
                hintStyle: TextStyle(color: Colors.black54, fontSize: 15.sp),
                prefixIcon: Icon(Icons.search_rounded, color: Colors.black),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG, vertical: NeonTheme.spacingMD),
              ),
            ),
          ),
          SizedBox(height: NeonTheme.spacingMD),
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: DropdownButtonFormField<String>(
                    value: _filterStatus,
                    items: ['All', 'Pending', 'Completed', 'Rescheduled']
                        .map((status) => DropdownMenuItem(
                              value: status,
                              child: Text(status),
                            ))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _filterStatus = value!;
                      });
                    },
                    decoration: InputDecoration(
                      labelText: 'Status',
                      labelStyle: TextStyle(color: Colors.black54),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      contentPadding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingMD, vertical: NeonTheme.spacingSM),
                    ),
                  ),
                ),
              ),
              SizedBox(width: NeonTheme.spacingMD),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime(2023),
                      lastDate: DateTime(2025),
                    );
                    if (date != null) {
                      setState(() {
                        _selectedDate = date;
                      });
                      _fetchFollowUps();
                    }
                  },
                  icon: Icon(Icons.calendar_today_rounded, size: 18.sp),
                  label: Text(
                    DateFormat('MMM dd, yyyy').format(_selectedDate),
                    style: TextStyle(fontSize: 13.sp),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: NeonTheme.neonGreen,
                    foregroundColor: Colors.black,
                    padding: EdgeInsets.symmetric(vertical: NeonTheme.spacingMD),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFollowUpCard(DailyFollowUp followUp) {
    final statusColor = _getStatusColor(followUp.status);
    return Container(
      margin: EdgeInsets.only(bottom: NeonTheme.spacingMD),
      decoration: NeonTheme.modernCard(accentColor: statusColor),
      child: ExpansionTile(
        backgroundColor: Colors.transparent,
        collapsedBackgroundColor: Colors.transparent,
        leading: Container(
          width: 48.w,
          height: 48.w,
          decoration: NeonTheme.iconContainer(statusColor),
          child: Center(
            child: Text(
              followUp.memberName.isNotEmpty ? followUp.memberName[0].toUpperCase() : '?',
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.bold,
                fontSize: 18.sp,
              ),
            ),
          ),
        ),
        title: Text(
          followUp.memberName,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16.sp,
            color: Colors.white,
          ),
        ),
        subtitle: Text(
          '${followUp.followUpType} • ${DateFormat('MMM dd, hh:mm a').format(followUp.followUpDate)}',
          style: TextStyle(
            fontSize: 12.sp,
            color: NeonTheme.textSecondary,
          ),
        ),
        trailing: Chip(
          label: Text(
            followUp.status,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.bold,
              color: statusColor,
            ),
          ),
          backgroundColor: statusColor.withOpacity(0.2),
          side: BorderSide(color: statusColor.withOpacity(0.5)),
        ),
        children: [
          Padding(
            padding: EdgeInsets.all(NeonTheme.spacingLG),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow('Member ID', followUp.memberId),
                _buildInfoRow('Phone', followUp.phone.isNotEmpty ? followUp.phone : 'N/A'),
                _buildInfoRow('Assigned To', followUp.assignedTo),
                SizedBox(height: NeonTheme.spacingSM),
                Text(
                  'Notes:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16.sp,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: NeonTheme.spacingXS),
                Text(
                  followUp.notes.isNotEmpty ? followUp.notes : 'No notes',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: NeonTheme.textSecondary,
                  ),
                ),
                SizedBox(height: NeonTheme.spacingLG),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ElevatedButton(
                      onPressed: () => _showEditFollowUpDialog(followUp),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: NeonTheme.bgCardLight,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG, vertical: NeonTheme.spacingMD),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: Text('EDIT', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    SizedBox(width: NeonTheme.spacingSM),
                    ElevatedButton(
                      onPressed: () async {
                        final updated = followUp.copyWith(status: 'Completed');
                        await _updateFollowUp(updated);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: NeonTheme.neonGreen,
                        foregroundColor: Colors.black,
                        padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG, vertical: NeonTheme.spacingMD),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: Text('MARK COMPLETED', style: TextStyle(fontWeight: FontWeight.bold)),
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

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: NeonTheme.spacingXS),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100.w,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14.sp,
                color: Colors.white,
              ),
            ),
          ),
          Text(': ', style: TextStyle(color: NeonTheme.textSecondary, fontSize: 14.sp)),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14.sp,
                color: NeonTheme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return NeonTheme.neonGreen;
      case 'pending':
        return NeonTheme.neonOrange;
      case 'rescheduled':
        return NeonTheme.neonBlue;
      default:
        return NeonTheme.textSecondary;
    }
  }

  void _showAddFollowUpDialog() {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) => _FollowUpForm(
        onSave: (DailyFollowUp followUp) async {
          Navigator.pop(context);
          await _createFollowUp(followUp);
        },
      ),
    );
  }

  void _showEditFollowUpDialog(DailyFollowUp followUp) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) => _FollowUpForm(
        followUp: followUp,
        onSave: (DailyFollowUp updatedFollowUp) async {
          Navigator.pop(context);
          await _updateFollowUp(updatedFollowUp);
        },
      ),
    );
  }
}

class _FollowUpForm extends StatefulWidget {
  final DailyFollowUp? followUp;
  final Function(DailyFollowUp) onSave;

  const _FollowUpForm({
    Key? key,
    this.followUp,
    required this.onSave,
  }) : super(key: key);

  @override
  __FollowUpFormState createState() => __FollowUpFormState();
}

class __FollowUpFormState extends State<_FollowUpForm> {
  final _formKey = GlobalKey<FormState>();
  late String _memberName;
  late String _memberId;
  late String _phone;
  late String _followUpType;
  late DateTime _followUpDate;
  late String _status;
  late String _notes;
  late String _assignedTo;

  final List<String> _followUpTypes = <String>[
    'Membership Renewal',
    'Payment Follow-up',
    'Trial Follow-up',
    'General Follow-up',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _memberName = widget.followUp?.memberName ?? '';
    _memberId = widget.followUp?.memberId ?? '';
    _phone = widget.followUp?.phone ?? '';
    _followUpType = widget.followUp?.followUpType ?? _followUpTypes.first;
    _followUpDate = widget.followUp?.followUpDate ?? DateTime.now();
    _status = widget.followUp?.status ?? 'Pending';
    _notes = widget.followUp?.notes ?? '';
    _assignedTo = widget.followUp?.assignedTo ?? 'Current User'; // In a real app, get current user
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: NeonTheme.bgCard,
      title: Text(
        widget.followUp == null ? 'Add Follow-up' : 'Edit Follow-up',
        style: TextStyle(color: Colors.white, fontSize: 20.sp, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: _memberName,
                style: TextStyle(color: Colors.black),
                decoration: InputDecoration(
                  labelText: 'Member Name',
                  labelStyle: TextStyle(color: Colors.black54),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter member name';
                  }
                  return null;
                },
                onSaved: (value) => _memberName = value!,
              ),
                SizedBox(height: NeonTheme.spacingLG),
              TextFormField(
                initialValue: _memberId,
                style: TextStyle(color: Colors.black),
                decoration: InputDecoration(
                  labelText: 'Member ID',
                  labelStyle: TextStyle(color: Colors.black54),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter member ID';
                  }
                  return null;
                },
                onSaved: (value) => _memberId = value!,
              ),
                SizedBox(height: NeonTheme.spacingLG),
              TextFormField(
                initialValue: _phone,
                style: TextStyle(color: Colors.black),
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Phone',
                  labelStyle: TextStyle(color: Colors.black54),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter phone number';
                  }
                  return null;
                },
                onSaved: (value) => _phone = value!,
              ),
                SizedBox(height: NeonTheme.spacingLG),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: DropdownButtonFormField<String>(
                  value: _followUpType,
                  decoration: InputDecoration(
                    labelText: 'Follow-up Type',
                    labelStyle: TextStyle(color: Colors.black54),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
                  ),
                  items: _followUpTypes
                      .map((type) => DropdownMenuItem(
                            value: type,
                            child: Text(type),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _followUpType = value!;
                    });
                  },
                ),
              ),
                SizedBox(height: NeonTheme.spacingLG),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _followUpDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (date != null) {
                          setState(() {
                            _followUpDate = date;
                          });
                        }
                      },
                      icon: Icon(Icons.calendar_today_rounded, size: 18.sp),
                      label: Text(DateFormat('MMM dd, yyyy').format(_followUpDate), style: TextStyle(fontSize: 12.sp)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: NeonTheme.neonGreen,
                        foregroundColor: Colors.black,
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.fromDateTime(_followUpDate),
                        );
                        if (time != null) {
                          setState(() {
                            _followUpDate = DateTime(
                              _followUpDate.year,
                              _followUpDate.month,
                              _followUpDate.day,
                              time.hour,
                              time.minute,
                            );
                          });
                        }
                      },
                      icon: Icon(Icons.access_time_rounded, size: 18.sp),
                      label: Text(DateFormat('hh:mm a').format(_followUpDate), style: TextStyle(fontSize: 12.sp)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: NeonTheme.neonBlue,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                      ),
                    ),
                  ),
                ],
              ),
                SizedBox(height: NeonTheme.spacingLG),
              TextFormField(
                initialValue: _notes,
                style: TextStyle(color: Colors.black),
                decoration: InputDecoration(
                  labelText: 'Notes',
                  labelStyle: TextStyle(color: Colors.black54),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
                maxLines: 3,
                onSaved: (value) => _notes = value ?? '',
              ),
              if (widget.followUp != null) ...[
                SizedBox(height: NeonTheme.spacingLG),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: DropdownButtonFormField<String>(
                    value: _status,
                    decoration: InputDecoration(
                      labelText: 'Status',
                      labelStyle: TextStyle(color: Colors.black54),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
                    ),
                    items: ['Pending', 'Completed', 'Rescheduled']
                        .map((status) => DropdownMenuItem(
                              value: status,
                              child: Text(status),
                            ))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _status = value!;
                      });
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('CANCEL', style: TextStyle(color: NeonTheme.textSecondary)),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              _saveForm();
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: NeonTheme.neonGreen,
            foregroundColor: Colors.black,
          ),
          child: Text('SAVE', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  void _saveForm() {
    if (_formKey.currentState?.validate() ?? false) {
      _formKey.currentState?.save();
      final DailyFollowUp followUp = DailyFollowUp(
        id: widget.followUp?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        memberId: _memberId,
        memberName: _memberName,
        phone: _phone,
        followUpType: _followUpType,
        followUpDate: _followUpDate,
        status: widget.followUp?.status ?? _status,
        notes: _notes,
        assignedTo: _assignedTo,
      );
      widget.onSave(followUp);
    }
  }
}
