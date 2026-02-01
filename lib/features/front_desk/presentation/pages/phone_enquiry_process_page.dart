import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import 'package:intl/intl.dart';

class PhoneEnquiryProcessPage extends StatefulWidget {
  const PhoneEnquiryProcessPage({super.key});

  @override
  State<PhoneEnquiryProcessPage> createState() => _PhoneEnquiryProcessPageState();
}

class _PhoneEnquiryProcessPageState extends State<PhoneEnquiryProcessPage> {
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _enquiries = [];
  String _filter = 'all'; // all, morning, evening, transferred
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _notesController = TextEditingController();
  String _enquiryType = 'phone';
  String _shift = 'morning'; // morning, evening
  DateTime? _enquiryDate;
  TimeOfDay? _preferredCallTime;

  @override
  void initState() {
    super.initState();
    _fetchEnquiries();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _fetchEnquiries() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching phone enquiries (filter: $_filter)...');
      // Backend: phone enquiries are stored in /enquiries with enquiry_type=phone
      final response = await api.ApiService().get('/enquiries', queryParams: {
        'type': 'phone',
      });
      final data = api.ApiService().handleResponse(response);
      print('✅ Phone enquiries response: ${data.runtimeType}');
      
      List<Map<String, dynamic>> enquiriesList = [];
      if (data is List) {
        enquiriesList = List<Map<String, dynamic>>.from((data as List).map((e) => e as Map<String, dynamic>));
      } else if (data is Map) {
        final dataMap = data as Map<String, dynamic>;
        final listData = dataMap['data'];
        if (listData is List) {
          enquiriesList = List<Map<String, dynamic>>.from((listData as List).map((e) => e as Map<String, dynamic>));
        }
      }
      
      print('✅ Parsed ${enquiriesList.length} enquiries');
      setState(() {
        // Try to recover "shift" from enquiry_source if present
        _enquiries = enquiriesList.map((e) {
          final source = e['enquiry_source'];
          String shift = 'unknown';
          if (e['shift'] != null) shift = e['shift'].toString();
          if (source is Map && source['shift'] != null) shift = source['shift'].toString();
          return <String, dynamic>{
            ...e,
            'shift': shift,
            'transferred': e['transferred'] == true,
          };
        }).toList();
      });
    } catch (e) {
      print('❌ Error fetching enquiries: $e');
      Get.snackbar('Error', 'Failed to fetch enquiries: ${e.toString()}');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _createEnquiry() async {
    if (!_formKey.currentState!.validate()) return;
    if (_enquiryDate == null) {
      Get.snackbar('Error', 'Please select enquiry date');
      return;
    }

    try {
      await api.ApiService().post(
        // Backend: POST /enquiries with enquiry_type=phone
        '/enquiries',
        body: {
          'name': _nameController.text,
          'phone': _phoneController.text,
          'email': _emailController.text,
          'enquiry_type': _enquiryType,
          'source': 'phone',
          // Store extra metadata inside enquiry_source for now (schema supports dict)
          'enquiry_source': {
            'shift': _shift,
            'enquiry_date': _enquiryDate!.toIso8601String().split('T')[0],
            'preferred_call_time': _preferredCallTime != null
                ? '${_preferredCallTime!.hour.toString().padLeft(2, '0')}:${_preferredCallTime!.minute.toString().padLeft(2, '0')}'
                : null,
          },
          'notes': _notesController.text,
        },
      );
      Get.snackbar('Success', 'Enquiry created successfully!', backgroundColor: NeonTheme.neonGreen, colorText: Colors.white);
      setState(() {
        _showForm = false;
        _nameController.clear();
        _phoneController.clear();
        _emailController.clear();
        _notesController.clear();
        _enquiryDate = null;
        _preferredCallTime = null;
      });
      _fetchEnquiries();
    } catch (e) {
      Get.snackbar('Error', 'Failed to create enquiry: ${e.toString()}');
    }
  }

  Future<void> _transferEnquiry(String enquiryId, String toShift) async {
    try {
      await api.ApiService().post(
        // Backend: POST /front_desk/automation/transfer_phone_enquiry?enquiry_id=
        '/front_desk/automation/transfer_phone_enquiry',
        queryParams: {
          'enquiry_id': enquiryId,
          'visited_at': DateTime.now().toIso8601String(),
        },
      );
      Get.snackbar('Success', 'Enquiry transferred!', backgroundColor: NeonTheme.neonGreen, colorText: Colors.white);
      _fetchEnquiries();
    } catch (e) {
      Get.snackbar('Error', 'Failed to transfer enquiry: ${e.toString()}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final morningEnquiries = _enquiries.where((e) => (e['shift'] ?? '').toString() == 'morning').length;
    final eveningEnquiries = _enquiries.where((e) => (e['shift'] ?? '').toString() == 'evening').length;
    final transferredEnquiries = _enquiries.where((e) => e['transferred'] == true).length;

    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => setState(() => _showForm = !_showForm),
        backgroundColor: NeonTheme.neonBlue,
        icon: Icon(_showForm ? Icons.close_rounded : Icons.add_rounded, color: Colors.black),
        label: Text(
          _showForm ? 'Close Form' : 'New Enquiry',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonBlue))
            : RefreshIndicator(
                onRefresh: _fetchEnquiries,
                color: NeonTheme.neonBlue,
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
                                color: NeonTheme.neonBlue.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.phone_in_talk_rounded,
                                color: NeonTheme.neonBlue,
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
                                    'PHONE ENQUIRY PROCESS',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage phone enquiries',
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
                    // Stats Cards
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildStatCard('Morning', '$morningEnquiries', Icons.wb_sunny_rounded, NeonTheme.neonOrange),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: _buildStatCard('Evening', '$eveningEnquiries', Icons.nightlight_round_rounded, NeonTheme.neonBlue),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: _buildStatCard('Transferred', '$transferredEnquiries', Icons.swap_horiz_rounded, NeonTheme.neonPurple),
                            ),
                          ],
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
                              _buildFilterTab('all', 'All'),
                              SizedBox(width: 8.w),
                              _buildFilterTab('morning', 'Morning'),
                              SizedBox(width: 8.w),
                              _buildFilterTab('evening', 'Evening'),
                              SizedBox(width: 8.w),
                              _buildFilterTab('transferred', 'Transferred'),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Create Form
                    if (_showForm)
                      SliverToBoxAdapter(
                        child: Container(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                          child: PremiumCard(
                            padding: EdgeInsets.all(20.w),
                            borderRadius: 20.0,
                            accentColor: NeonTheme.neonBlue,
                            enableGlow: true,
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('New Phone Enquiry', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                              SizedBox(height: 20.h),
                              _buildFormField(
                                controller: _nameController,
                                label: 'Name *',
                                icon: Icons.person_rounded,
                                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                              ),
                              SizedBox(height: 16.h),
                              _buildFormField(
                                controller: _phoneController,
                                label: 'Phone *',
                                icon: Icons.phone_rounded,
                                keyboardType: TextInputType.phone,
                                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                              ),
                              SizedBox(height: 16.h),
                              _buildFormField(
                                controller: _emailController,
                                label: 'Email',
                                icon: Icons.email_rounded,
                                keyboardType: TextInputType.emailAddress,
                              ),
                              SizedBox(height: 16.h),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 12.w),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.95),
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                                child: DropdownButtonFormField<String>(
                                  value: _shift,
                                  decoration: InputDecoration(
                                    labelText: 'Shift',
                                    labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                    border: InputBorder.none,
                                    prefixIcon: Icon(Icons.access_time_rounded, color: NeonTheme.textSecondary),
                                  ),
                                  dropdownColor: Colors.white,
                                  style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                                  items: const [
                                    DropdownMenuItem(value: 'morning', child: Text('Morning Shift')),
                                    DropdownMenuItem(value: 'evening', child: Text('Evening Shift')),
                                  ],
                                  onChanged: (value) => setState(() => _shift = value ?? 'morning'),
                                ),
                              ),
                              SizedBox(height: 16.h),
                              GestureDetector(
                                onTap: () async {
                                  final date = await showDatePicker(
                                    context: context,
                                    initialDate: _enquiryDate ?? DateTime.now(),
                                    firstDate: DateTime(2020),
                                    lastDate: DateTime.now(),
                                    builder: (context, child) {
                                      return Theme(
                                        data: Theme.of(context).copyWith(
                                          colorScheme: ColorScheme.dark(
                                            primary: NeonTheme.neonBlue,
                                            surface: NeonTheme.bgCard,
                                          ),
                                        ),
                                        child: child!,
                                      );
                                    },
                                  );
                                  if (date != null) {
                                    setState(() => _enquiryDate = date);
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
                                        _enquiryDate != null
                                            ? DateFormat('yyyy-MM-dd').format(_enquiryDate!)
                                            : 'Select Enquiry Date *',
                                        style: TextStyle(
                                          color: _enquiryDate != null ? NeonTheme.textPrimary : NeonTheme.textSecondary,
                                          fontSize: 15.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 16.h),
                              GestureDetector(
                                onTap: () async {
                                  final time = await showTimePicker(
                                    context: context,
                                    initialTime: _preferredCallTime ?? TimeOfDay.now(),
                                  );
                                  if (time != null) {
                                    setState(() => _preferredCallTime = time);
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
                                      Icon(Icons.schedule_rounded, color: NeonTheme.textSecondary),
                                      SizedBox(width: 12.w),
                                      Text(
                                        _preferredCallTime != null
                                            ? _preferredCallTime!.format(context)
                                            : 'Select Preferred Call Time',
                                        style: TextStyle(
                                          color: _preferredCallTime != null ? NeonTheme.textPrimary : NeonTheme.textSecondary,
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
                                      onPressed: _createEnquiry,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: NeonTheme.neonBlue,
                                        foregroundColor: Colors.white,
                                        padding: EdgeInsets.symmetric(vertical: 14.h),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                                      ),
                                      child: Text('Create', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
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
                          'Phone Enquiries',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    // Enquiries List
                    _enquiries.isEmpty
                        ? SliverToBoxAdapter(
                            child: Container(
                              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                              child: PremiumCard(
                                padding: EdgeInsets.all(40.w),
                                borderRadius: 20.0,
                                accentColor: NeonTheme.neonBlue,
                                child: Column(
                                  children: [
                                    Icon(Icons.phone_disabled_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                    SizedBox(height: 20.h),
                                    Text(
                                      'No enquiries found',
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
                                  child: _buildEnquiryCard(_enquiries[index]),
                                );
                              },
                              childCount: _enquiries.length,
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

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return PremiumStatCard(
      title: title,
      value: value,
      icon: icon,
      accentColor: color,
    );
  }

  Widget _buildOldStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(icon, color: color, size: 20.sp),
          ),
          SizedBox(height: 8.h),
          Text(value, style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
          SizedBox(height: 4.h),
          Text(title, style: TextStyle(fontSize: 11.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildFilterTab(String filter, String label) {
    final isSelected = _filter == filter;
    return GestureDetector(
      onTap: () {
        setState(() {
          _filter = filter;
          _fetchEnquiries();
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isSelected ? NeonTheme.neonBlue : NeonTheme.bgCard,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? NeonTheme.neonBlue : NeonTheme.bgCardLight,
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
    TextInputType? keyboardType,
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
        keyboardType: keyboardType,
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

  Widget _buildEnquiryCard(Map<String, dynamic> enquiry) {
    final name = enquiry['name'] ?? 'Unknown';
    final phone = enquiry['phone'] ?? 'N/A';
    final enquiryDate = enquiry['enquiry_date'] != null
        ? DateTime.tryParse(enquiry['enquiry_date'].toString())
        : null;
    final shift = (enquiry['shift'] ?? 'morning').toString();
    final isTransferred = enquiry['transferred'] == true;
    final preferredTime = enquiry['preferred_call_time'] ?? '';
    final notes = enquiry['notes'] ?? '';
    final enquiryId = (enquiry['id'] ?? enquiry['_id'] ?? '').toString();

    final shiftColor = shift == 'morning' ? NeonTheme.neonOrange : NeonTheme.neonBlue;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: shiftColor.withOpacity(0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: NeonTheme.neonBlue.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(Icons.phone_rounded, color: NeonTheme.neonBlue, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                    SizedBox(height: 4.h),
                    Text(phone, style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary)),
                  ],
                ),
              ),
              Column(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: shiftColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      shift.toUpperCase(),
                      style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold, color: shiftColor),
                    ),
                  ),
                  if (isTransferred) ...[
                    SizedBox(height: 4.h),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: NeonTheme.warning.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        'TRANSFERRED',
                        style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold, color: NeonTheme.warning),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Container(height: 1, color: NeonTheme.bgCardLight),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Date', style: TextStyle(fontSize: 11.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600)),
                    SizedBox(height: 4.h),
                    Text(
                      enquiryDate != null ? DateFormat('dd MMM yyyy').format(enquiryDate) : 'N/A',
                      style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.white),
                    ),
                  ],
                ),
              ),
              if (preferredTime.toString().isNotEmpty)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Preferred Time', style: TextStyle(fontSize: 11.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600)),
                      SizedBox(height: 4.h),
                      Text(
                        preferredTime.toString(),
                        style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.white),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          if (notes.toString().isNotEmpty) ...[
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: NeonTheme.bgCardLight,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.note_outlined, size: 16.sp, color: NeonTheme.textSecondary),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text('Notes: $notes', style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary)),
                  ),
                ],
              ),
            ),
          ],
          if (!isTransferred) ...[
            SizedBox(height: 12.h),
            ElevatedButton(
              onPressed: () => _transferEnquiry(enquiryId, shift == 'morning' ? 'evening' : 'morning'),
              style: ElevatedButton.styleFrom(
                backgroundColor: NeonTheme.neonPurple,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 10.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                minimumSize: Size(double.infinity, 0),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.swap_horiz_rounded, size: 18.sp),
                  SizedBox(width: 8.w),
                  Text('Transfer to ${shift == 'morning' ? 'Evening' : 'Morning'}', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
