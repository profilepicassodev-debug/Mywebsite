import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class MembershipFreezePage extends StatefulWidget {
  const MembershipFreezePage({super.key});

  @override
  State<MembershipFreezePage> createState() => _MembershipFreezePageState();
}

class _MembershipFreezePageState extends State<MembershipFreezePage> {
  List<Map<String, dynamic>> _freezes = [];
  List<Map<String, dynamic>> _members = [];
  bool _loading = true;
  String _searchTerm = '';
  String? _fromDate;
  String? _toDate;
  String _statusFilter = 'all';
  Map<String, dynamic>? _editingFreeze;
  bool _showModal = false;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _loading = true);
    try {
      await Future.wait([
        _fetchFreezes(),
        _fetchMembers(),
      ]);
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _fetchFreezes() async {
    try {
      final params = <String, String>{};
      if (_fromDate != null) params['from_date'] = _fromDate!;
      if (_toDate != null) params['to_date'] = _toDate!;
      if (_statusFilter != 'all') params['status'] = _statusFilter;

      final response = await api.freezeApi.getAll(params: params);
      List<Map<String, dynamic>> freezesList = [];

      if (response is List) {
        freezesList = List<Map<String, dynamic>>.from(
          response.map((e) => e as Map<String, dynamic>),
        );
      } else if (response is Map) {
        final responseMap = response as Map<String, dynamic>;
        final responseData = responseMap['data'];
        if (responseData is List) {
          freezesList = (responseData as List).map<Map<String, dynamic>>((e) => e as Map<String, dynamic>).toList();
        }
      }

      setState(() => _freezes = freezesList);
    } catch (e) {
      Get.snackbar('Error', 'Failed to load freeze requests: ${e.toString()}');
    }
  }

  Future<void> _fetchMembers() async {
    try {
      final response = await api.membersApi.getAll(params: {
        'limit': '5000',
        'page': '1',
      });

      List<Map<String, dynamic>> membersList = [];
      if (response is List) {
        membersList = List<Map<String, dynamic>>.from(
          response.map((e) => e as Map<String, dynamic>),
        );
      } else if (response is Map) {
        final data = response['data'];
        if (data is List) {
          membersList = List<Map<String, dynamic>>.from(
            data.map((e) => e as Map<String, dynamic>),
          );
        } else if (data is Map && data['data'] is List) {
          membersList = List<Map<String, dynamic>>.from(
            (data['data'] as List).map((e) => e as Map<String, dynamic>),
          );
        }
      }

      setState(() => _members = membersList);
    } catch (e) {
      print('Error fetching members: $e');
    }
  }

  List<Map<String, dynamic>> get _filteredFreezes {
    var filtered = _freezes;

    if (_searchTerm.isNotEmpty) {
      filtered = filtered.where((freeze) {
        final member = freeze['member'] as Map<String, dynamic>?;
        if (member == null) return false;
        final name = '${member['first_name'] ?? ''} ${member['last_name'] ?? ''}'
            .toLowerCase();
        final email = (member['email'] ?? '').toString().toLowerCase();
        final phone = (member['phone'] ?? '').toString();
        final query = _searchTerm.toLowerCase();
        return name.contains(query) ||
            email.contains(query) ||
            phone.contains(query);
      }).toList();
    }

    return filtered;
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '--';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd-MM-yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  String _formatPeriod(String? start, String? end) {
    return '${_formatDate(start)} To ${_formatDate(end)}';
  }

  Widget _buildStatusBadge(String? status) {
    Color color;
    String label;

    switch (status?.toLowerCase()) {
      case 'approved':
        color = Colors.green;
        label = 'Approved';
        break;
      case 'pending':
        color = Colors.orange;
        label = 'Pending';
        break;
      case 'rejected':
        color = Colors.red;
        label = 'Rejected';
        break;
      case 'active':
        color = Colors.blue;
        label = 'Active';
        break;
      default:
        color = Colors.grey;
        label = status ?? 'Unknown';
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Future<void> _handleApprove(String id) async {
    try {
      await api.freezeApi.approve(id);
      Get.snackbar('Success', 'Freeze request approved',
          backgroundColor: Colors.green, colorText: Colors.white);
      _fetchFreezes();
    } catch (e) {
      Get.snackbar('Error', 'Failed to approve: ${e.toString()}');
    }
  }

  Future<void> _handleDelete(String id) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('Confirm Delete', style: TextStyle(color: Colors.white)),
        content: const Text('Are you sure you want to delete this freeze request?',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await api.freezeApi.delete(id);
        Get.snackbar('Success', 'Freeze request deleted',
            backgroundColor: Colors.green, colorText: Colors.white);
        _fetchFreezes();
      } catch (e) {
        Get.snackbar('Error', 'Failed to delete: ${e.toString()}');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Membership Freezing',
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () {
              setState(() {
                _editingFreeze = null;
                _showModal = true;
              });
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Filters
                PremiumCard(
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Column(
                      children: [
                        // Search
                        TextField(
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Search by name, email, or phone',
                            hintStyle: TextStyle(color: Colors.white54),
                            prefixIcon: const Icon(Icons.search, color: Colors.white54),
                            filled: true,
                            fillColor: Colors.grey[900],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12.r),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          onChanged: (value) {
                            setState(() => _searchTerm = value);
                          },
                        ),
                        SizedBox(height: 12.h),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                style: const TextStyle(color: Colors.white),
                                decoration: InputDecoration(
                                  hintText: 'From Date',
                                  hintStyle: TextStyle(color: Colors.white54),
                                  filled: true,
                                  fillColor: Colors.grey[900],
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                                readOnly: true,
                                onTap: () async {
                                  final date = await showDatePicker(
                                    context: context,
                                    initialDate: DateTime.now(),
                                    firstDate: DateTime(2020),
                                    lastDate: DateTime(2030),
                                  );
                                  if (date != null) {
                                    setState(() {
                                      _fromDate = DateFormat('yyyy-MM-dd').format(date);
                                    });
                                    _fetchFreezes();
                                  }
                                },
                                controller: TextEditingController(
                                  text: _fromDate != null
                                      ? _formatDate(_fromDate)
                                      : '',
                                ),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: TextField(
                                style: const TextStyle(color: Colors.white),
                                decoration: InputDecoration(
                                  hintText: 'To Date',
                                  hintStyle: TextStyle(color: Colors.white54),
                                  filled: true,
                                  fillColor: Colors.grey[900],
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                                readOnly: true,
                                onTap: () async {
                                  final date = await showDatePicker(
                                    context: context,
                                    initialDate: DateTime.now(),
                                    firstDate: DateTime(2020),
                                    lastDate: DateTime(2030),
                                  );
                                  if (date != null) {
                                    setState(() {
                                      _toDate = DateFormat('yyyy-MM-dd').format(date);
                                    });
                                    _fetchFreezes();
                                  }
                                },
                                controller: TextEditingController(
                                  text: _toDate != null ? _formatDate(_toDate) : '',
                                ),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: _statusFilter,
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: Colors.grey[900],
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                                dropdownColor: Colors.grey[900],
                                style: const TextStyle(color: Colors.white),
                                items: ['all', 'pending', 'approved', 'rejected', 'active']
                                    .map((status) => DropdownMenuItem(
                                          value: status,
                                          child: Text(status.toUpperCase()),
                                        ))
                                    .toList(),
                                onChanged: (value) {
                                  setState(() => _statusFilter = value ?? 'all');
                                  _fetchFreezes();
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // List
                Expanded(
                  child: _filteredFreezes.isEmpty
                      ? Center(
                          child: Text(
                            'No freeze requests found',
                            style: TextStyle(color: Colors.white54, fontSize: 16.sp),
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.all(16.w),
                          itemCount: _filteredFreezes.length,
                          itemBuilder: (context, index) {
                            final freeze = _filteredFreezes[index];
                            final member = freeze['member'] as Map<String, dynamic>?;
                            final memberName = member != null
                                ? '${member['first_name'] ?? ''} ${member['last_name'] ?? ''}'
                                    .trim()
                                : 'Unknown Member';

                            return PremiumCard(
                              margin: EdgeInsets.only(bottom: 12.h),
                              child: Padding(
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
                                                memberName,
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 18.sp,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              if (member != null) ...[
                                                if (member['phone'] != null)
                                                  Text(
                                                    member['phone'].toString(),
                                                    style: TextStyle(
                                                      color: Colors.white70,
                                                      fontSize: 14.sp,
                                                    ),
                                                  ),
                                                if (member['email'] != null)
                                                  Text(
                                                    member['email'].toString(),
                                                    style: TextStyle(
                                                      color: Colors.white70,
                                                      fontSize: 14.sp,
                                                    ),
                                                  ),
                                              ],
                                            ],
                                          ),
                                        ),
                                        _buildStatusBadge(freeze['status']?.toString()),
                                      ],
                                    ),
                                    SizedBox(height: 12.h),
                                    Text(
                                      'Period: ${_formatPeriod(freeze['start_date']?.toString(), freeze['end_date']?.toString())}',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 14.sp,
                                      ),
                                    ),
                                    if (freeze['reason_type'] != null ||
                                        freeze['reason'] != null) ...[
                                      SizedBox(height: 8.h),
                                      Text(
                                        'Reason: ${freeze['reason_type'] ?? freeze['reason'] ?? 'N/A'}',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 14.sp,
                                        ),
                                      ),
                                    ],
                                    SizedBox(height: 12.h),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        if (freeze['status']?.toString().toLowerCase() ==
                                            'pending')
                                          TextButton.icon(
                                            onPressed: () =>
                                                _handleApprove(freeze['id'].toString()),
                                            icon: const Icon(Icons.check, color: Colors.green),
                                            label: const Text('Approve',
                                                style: TextStyle(color: Colors.green)),
                                          ),
                                        SizedBox(width: 8.w),
                                        IconButton(
                                          icon: const Icon(Icons.edit, color: Colors.blue),
                                          onPressed: () {
                                            setState(() {
                                              _editingFreeze = freeze;
                                              _showModal = true;
                                            });
                                          },
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete, color: Colors.red),
                                          onPressed: () =>
                                              _handleDelete(freeze['id'].toString()),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            _editingFreeze = null;
            _showModal = true;
          });
        },
        child: const Icon(Icons.add),
      ),
        ),
        if (_showModal) _buildFreezeModal(),
      ],
    );
  }

  Widget _buildFreezeModal() {
    if (!_showModal) return const SizedBox.shrink();

    String? selectedMemberId = _editingFreeze?['member_id']?.toString();
    String startDate = _editingFreeze?['start_date'] != null
        ? DateFormat('yyyy-MM-dd').format(DateTime.parse(_editingFreeze!['start_date']))
        : '';
    String endDate = _editingFreeze?['end_date'] != null
        ? DateFormat('yyyy-MM-dd').format(DateTime.parse(_editingFreeze!['end_date']))
        : '';
    String reasonType = _editingFreeze?['reason_type']?.toString() ?? '';
    String reason = _editingFreeze?['reason']?.toString() ?? '';
    String comments = _editingFreeze?['comments']?.toString() ?? '';

    return StatefulBuilder(
      builder: (context, setModalState) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Padding(
                  padding: EdgeInsets.all(20.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _editingFreeze == null ? 'Add Freezing Member' : 'Edit Freezing Member',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () {
                          setState(() {
                            _showModal = false;
                            _editingFreeze = null;
                          });
                        },
                      ),
                    ],
                  ),
                ),
                // Form
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Member Selection
                        DropdownButtonFormField<String>(
                          value: selectedMemberId,
                          decoration: InputDecoration(
                            labelText: 'Member *',
                            labelStyle: const TextStyle(color: Colors.white70),
                            filled: true,
                            fillColor: Colors.grey[800],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          dropdownColor: Colors.grey[800],
                          style: const TextStyle(color: Colors.white),
                          items: _members.map((member) {
                            final name = '${member['first_name'] ?? ''} ${member['last_name'] ?? ''}';
                            final phone = member['phone']?.toString() ?? '';
                            return DropdownMenuItem(
                              value: member['id']?.toString(),
                              child: Text('$name - $phone'),
                            );
                          }).toList(),
                          onChanged: _editingFreeze == null
                              ? (value) => setModalState(() => selectedMemberId = value)
                              : null,
                        ),
                        SizedBox(height: 16.h),
                        // Dates
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                style: const TextStyle(color: Colors.white),
                                decoration: InputDecoration(
                                  labelText: 'Start Date *',
                                  labelStyle: const TextStyle(color: Colors.white70),
                                  filled: true,
                                  fillColor: Colors.grey[800],
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                ),
                                readOnly: true,
                                controller: TextEditingController(text: startDate),
                                onTap: () async {
                                  final date = await showDatePicker(
                                    context: context,
                                    initialDate: DateTime.now(),
                                    firstDate: DateTime(2020),
                                    lastDate: DateTime(2030),
                                  );
                                  if (date != null) {
                                    setModalState(() {
                                      startDate = DateFormat('yyyy-MM-dd').format(date);
                                    });
                                  }
                                },
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: TextField(
                                style: const TextStyle(color: Colors.white),
                                decoration: InputDecoration(
                                  labelText: 'End Date *',
                                  labelStyle: const TextStyle(color: Colors.white70),
                                  filled: true,
                                  fillColor: Colors.grey[800],
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                ),
                                readOnly: true,
                                controller: TextEditingController(text: endDate),
                                onTap: () async {
                                  final date = await showDatePicker(
                                    context: context,
                                    initialDate: DateTime.now(),
                                    firstDate: DateTime(2020),
                                    lastDate: DateTime(2030),
                                  );
                                  if (date != null) {
                                    setModalState(() {
                                      endDate = DateFormat('yyyy-MM-dd').format(date);
                                    });
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16.h),
                        // Reason Type
                        DropdownButtonFormField<String>(
                          value: reasonType.isEmpty ? null : reasonType,
                          decoration: InputDecoration(
                            labelText: 'Reason Type',
                            labelStyle: const TextStyle(color: Colors.white70),
                            filled: true,
                            fillColor: Colors.grey[800],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          dropdownColor: Colors.grey[800],
                          style: const TextStyle(color: Colors.white),
                          items: [
                            'Medical Reason',
                            'Religious Rituals',
                            'Owner\'s Request',
                            'Other'
                          ].map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                          onChanged: (value) => setModalState(() => reasonType = value ?? ''),
                        ),
                        if (reasonType.isNotEmpty) ...[
                          SizedBox(height: 16.h),
                          TextField(
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              labelText: reasonType == 'Other' ? 'Details' : 'Sub-reason',
                              labelStyle: const TextStyle(color: Colors.white70),
                              filled: true,
                              fillColor: Colors.grey[800],
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                            ),
                            controller: TextEditingController(text: reason),
                            onChanged: (value) => setModalState(() => reason = value),
                          ),
                        ],
                        SizedBox(height: 16.h),
                        // Comments
                        TextField(
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: 'Comments',
                            labelStyle: const TextStyle(color: Colors.white70),
                            filled: true,
                            fillColor: Colors.grey[800],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          maxLines: 4,
                          controller: TextEditingController(text: comments),
                          onChanged: (value) => setModalState(() => comments = value),
                        ),
                        SizedBox(height: 20.h),
                        // Buttons
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _showModal = false;
                                  _editingFreeze = null;
                                });
                              },
                              child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
                            ),
                            SizedBox(width: 12.w),
                            ElevatedButton(
                              onPressed: () async {
                                if (selectedMemberId == null ||
                                    startDate.isEmpty ||
                                    endDate.isEmpty) {
                                  Get.snackbar('Error', 'Please fill all required fields');
                                  return;
                                }

                                try {
                                  final data = {
                                    'member_id': selectedMemberId,
                                    'start_date': startDate,
                                    'end_date': endDate,
                                    if (reasonType.isNotEmpty) 'reason_type': reasonType,
                                    if (reason.isNotEmpty) 'reason': reason,
                                    if (comments.isNotEmpty) 'comments': comments,
                                  };

                                  if (_editingFreeze != null) {
                                    await api.freezeApi.update(_editingFreeze!['id'].toString(), data);
                                    Get.snackbar('Success', 'Freeze updated successfully',
                                        backgroundColor: Colors.green, colorText: Colors.white);
                                  } else {
                                    await api.freezeApi.create(data);
                                    Get.snackbar('Success', 'Freeze created successfully',
                                        backgroundColor: Colors.green, colorText: Colors.white);
                                  }

                                  setState(() {
                                    _showModal = false;
                                    _editingFreeze = null;
                                  });
                                  _fetchFreezes();
                                } catch (e) {
                                  Get.snackbar('Error', 'Failed to save: ${e.toString()}');
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: NeonTheme.neonBlue,
                              ),
                              child: const Text('Save', style: TextStyle(color: Colors.white)),
                            ),
                          ],
                        ),
                        SizedBox(height: 20.h),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

