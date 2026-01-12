import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/routing/app_routes.dart';

class AdminClassesPage extends StatefulWidget {
  const AdminClassesPage({super.key});

  @override
  State<AdminClassesPage> createState() => _AdminClassesPageState();
}

class _AdminClassesPageState extends State<AdminClassesPage> {
  final RxList<dynamic> _classes = <dynamic>[].obs;
  final RxList<dynamic> _trainers = <dynamic>[].obs;
  final RxBool _isLoading = true.obs;
  final RxBool _showForm = false.obs;
  final RxString _filter = 'all'.obs;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _startTimeController = TextEditingController();
  final TextEditingController _endTimeController = TextEditingController();
  final TextEditingController _capacityController = TextEditingController();
  final RxString _type = 'yoga'.obs;
  final RxString _status = 'upcoming'.obs;
  final RxString _trainerId = ''.obs;

  @override
  void initState() {
    super.initState();
    _dateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _fetchData();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _dateController.dispose();
    _startTimeController.dispose();
    _endTimeController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  Future<void> _fetchData() async {
    _isLoading.value = true;
    try {
      final classesResponse = await api.classesApi.getAll();
      final trainersResponse = await api.staffApi.getAll(params: {'role': 'trainer'});

      if (classesResponse is List) {
        _classes.value = classesResponse;
      } else {
        try {
          final mapResponse = classesResponse as Map;
          final data = mapResponse['data'];
          _classes.value = data != null && data is List ? data : <dynamic>[];
        } catch (e) {
          _classes.value = <dynamic>[];
        }
      }

      if (trainersResponse is List) {
        _trainers.value = trainersResponse;
      } else {
        try {
          final mapResponse = trainersResponse as Map;
          final data = mapResponse['data'];
          _trainers.value = data != null && data is List ? data : <dynamic>[];
        } catch (e) {
          _trainers.value = <dynamic>[];
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch data: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> _createClass() async {
    if (_titleController.text.isEmpty ||
        _descriptionController.text.isEmpty ||
        _trainerId.value.isEmpty ||
        _capacityController.text.isEmpty) {
      Get.snackbar('Error', 'Please fill all required fields.');
      return;
    }

    try {
      final payload = {
        'title': _titleController.text,
        'description': _descriptionController.text,
        'type': _type.value,
        'trainer': _trainerId.value,
        'date': _dateController.text,
        'startTime': _startTimeController.text,
        'endTime': _endTimeController.text,
        'capacity': int.parse(_capacityController.text),
        'status': _status.value,
      };
      await api.classesApi.create(payload);
      Get.snackbar('Success', 'Class created successfully!');
      _showForm.value = false;
      _clearForm();
      _fetchData();
    } catch (e) {
      Get.snackbar('Error', 'Failed to create class: $e');
    }
  }

  void _clearForm() {
    _titleController.clear();
    _descriptionController.clear();
    _dateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _startTimeController.clear();
    _endTimeController.clear();
    _capacityController.clear();
    _type.value = 'yoga';
    _status.value = 'upcoming';
    _trainerId.value = '';
  }

  String _getTrainerName(String trainerId) {
    final trainer = _trainers.firstWhereOrNull((t) => t['id'] == trainerId);
    return trainer != null ? '${trainer['name'] ?? trainer['first_name'] ?? 'Unknown'}' : 'Unknown';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        title: Text(
          'CLASSES',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: Colors.white,
            fontSize: 18.sp,
            letterSpacing: 2.0,
          ),
        ),
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => Get.toNamed(AppRoutes.adminClassesSchedule),
            icon: Icon(Icons.calendar_today_rounded, color: NeonTheme.neonGreen, size: 24.sp),
            tooltip: 'View Schedule',
          ),
          IconButton(
            onPressed: () => _showForm.value = !_showForm.value,
            icon: Icon(Icons.add_rounded, color: NeonTheme.neonBlue, size: 24.sp),
            tooltip: 'New Class',
          ),
        ],
      ),
      body: Obx(() {
        if (_isLoading.value) {
          return Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonGreen),
              strokeWidth: 3,
            ),
          );
        }

        final filteredClasses = _filter.value == 'all'
            ? _classes
            : _classes.where((c) => c['status'] == _filter.value).toList();

        return RefreshIndicator(
          onRefresh: _fetchData,
          color: NeonTheme.neonGreen,
          backgroundColor: NeonTheme.bgCard,
          child: Column(
            children: [
              // Filter Pills
              Container(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterPill('All', 'all', _classes.length),
                      SizedBox(width: 10.w),
                      _buildFilterPill('Upcoming', 'upcoming', _classes.where((c) => c['status'] == 'upcoming').length),
                      SizedBox(width: 10.w),
                      _buildFilterPill('Ongoing', 'ongoing', _classes.where((c) => c['status'] == 'ongoing').length),
                      SizedBox(width: 10.w),
                      _buildFilterPill('Completed', 'completed', _classes.where((c) => c['status'] == 'completed').length),
                    ],
                  ),
                ),
              ),

              // Create Class Form
              Obx(() => _showForm.value
                  ? Container(
                      margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                      padding: EdgeInsets.all(20.w),
                      decoration: BoxDecoration(
                        color: NeonTheme.bgCard,
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CREATE NEW CLASS',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 16.sp,
                              color: Colors.white,
                              letterSpacing: 1.5,
                            ),
                          ),
                          SizedBox(height: 20.h),
                          _buildFormField(
                            controller: _titleController,
                            hintText: 'Class Title',
                            icon: Icons.menu_book_rounded,
                          ),
                          SizedBox(height: 12.h),
                          _buildFormField(
                            controller: _descriptionController,
                            hintText: 'Description',
                            icon: Icons.description_rounded,
                            maxLines: 3,
                          ),
                          SizedBox(height: 12.h),
                          _buildDropdown<String>(
                            value: _type.value,
                            hint: 'Class Type',
                            items: const ['yoga', 'hiit', 'pilates', 'spinning', 'zumba', 'crossfit', 'boxing', 'dance', 'other'],
                            onChanged: (value) => _type.value = value ?? 'yoga',
                          ),
                          SizedBox(height: 12.h),
                          _buildTrainerDropdown(),
                          SizedBox(height: 12.h),
                          GestureDetector(
                            onTap: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: DateTime.now(),
                                firstDate: DateTime.now(),
                                lastDate: DateTime.now().add(const Duration(days: 365)),
                                builder: (context, child) {
                                  return Theme(
                                    data: ThemeData.dark(),
                                    child: child!,
                                  );
                                },
                              );
                              if (date != null) {
                                _dateController.text = DateFormat('yyyy-MM-dd').format(date);
                              }
                            },
                            child: AbsorbPointer(
                              child: _buildFormField(
                                controller: _dateController,
                                hintText: 'Date',
                                icon: Icons.calendar_today_rounded,
                              ),
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Row(
                            children: [
                              Expanded(
                                child: _buildFormField(
                                  controller: _startTimeController,
                                  hintText: 'Start Time',
                                  icon: Icons.access_time_rounded,
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: _buildFormField(
                                  controller: _endTimeController,
                                  hintText: 'End Time',
                                  icon: Icons.access_time_rounded,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),
                          _buildFormField(
                            controller: _capacityController,
                            hintText: 'Capacity',
                            icon: Icons.people_rounded,
                            keyboardType: TextInputType.number,
                          ),
                          SizedBox(height: 20.h),
                          GestureDetector(
                            onTap: _createClass,
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 16.h),
                              decoration: BoxDecoration(
                                color: NeonTheme.neonGreen,
                                borderRadius: BorderRadius.circular(100.r),
                              ),
                              child: Center(
                                child: Text(
                                  'CREATE CLASS',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.black,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox.shrink()),

              // Classes List
              Expanded(
                child: filteredClasses.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.fitness_center_rounded, size: 80.sp, color: NeonTheme.textTertiary),
                            SizedBox(height: 20.h),
                            Text(
                              'No classes found',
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
                      )
                    : ListView.builder(
                        itemCount: filteredClasses.length,
                        padding: EdgeInsets.all(20.w),
                        itemBuilder: (context, index) {
                          final classItem = filteredClasses[index];
                          return _buildClassCard(classItem);
                        },
                      ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildFilterPill(String label, String value, int count) {
    return Obx(() {
      final isActive = _filter.value == value;
      return GestureDetector(
        onTap: () => _filter.value = value,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: isActive ? NeonTheme.neonGreen : NeonTheme.bgCard,
            borderRadius: BorderRadius.circular(100.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: isActive ? Colors.black : NeonTheme.textSecondary,
                ),
              ),
              SizedBox(width: 8.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: isActive ? Colors.black.withOpacity(0.2) : NeonTheme.bgCardLight,
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w800,
                    color: isActive ? Colors.black : NeonTheme.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildFormField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        style: TextStyle(color: Colors.black, fontSize: 15.sp, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(color: Colors.black54, fontSize: 15.sp),
          prefixIcon: Icon(icon, color: Colors.black, size: 22.sp),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        ),
      ),
    );
  }

  Widget _buildDropdown<T>({
    required T? value,
    required String hint,
    required List<T> items,
    required Function(T?) onChanged,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: DropdownButtonFormField<T>(
        value: value,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.black54, fontSize: 15.sp),
          border: InputBorder.none,
        ),
        dropdownColor: Colors.white,
        style: TextStyle(color: Colors.black, fontSize: 15.sp, fontWeight: FontWeight.w500),
        items: items.map((item) => DropdownMenuItem(
          value: item,
          child: Text(item.toString().toUpperCase()),
        )).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildTrainerDropdown() {
    return Obx(() => Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: DropdownButtonFormField<String>(
        value: _trainerId.value.isEmpty ? null : _trainerId.value,
        decoration: InputDecoration(
          hintText: 'Select Trainer',
          hintStyle: TextStyle(color: Colors.black54, fontSize: 15.sp),
          border: InputBorder.none,
        ),
        dropdownColor: Colors.white,
        style: TextStyle(color: Colors.black, fontSize: 15.sp, fontWeight: FontWeight.w500),
        items: _trainers.map<DropdownMenuItem<String>>((trainer) {
          return DropdownMenuItem<String>(
            value: trainer['id']?.toString(),
            child: Text(_getTrainerName(trainer['id']?.toString() ?? '')),
          );
        }).toList(),
        onChanged: (value) => _trainerId.value = value ?? '',
      ),
    ));
  }

  Widget _buildClassCard(Map<String, dynamic> classItem) {
    final title = classItem['title'] ?? 'Untitled';
    final type = classItem['type'] ?? 'other';
    final status = classItem['status'] ?? 'upcoming';
    final date = classItem['date'] ?? '';
    final startTime = classItem['startTime'] ?? classItem['start_time'] ?? '';
    final capacity = classItem['capacity'] ?? 0;
    final attendees = (classItem['attendees'] as List?)?.length ?? 0;
    final trainer = _getTrainerName(classItem['trainer'] ?? classItem['trainer_id'] ?? '');

    Color statusColor;
    IconData statusIcon;
    switch (status) {
      case 'completed':
        statusColor = NeonTheme.neonGreen;
        statusIcon = Icons.check_circle_rounded;
        break;
      case 'ongoing':
        statusColor = NeonTheme.neonYellow;
        statusIcon = Icons.play_circle_rounded;
        break;
      case 'cancelled':
        statusColor = NeonTheme.neonRed;
        statusIcon = Icons.cancel_rounded;
        break;
      default:
        statusColor = NeonTheme.neonBlue;
        statusIcon = Icons.schedule_rounded;
    }

    Color typeColor;
    switch (type.toLowerCase()) {
      case 'yoga':
        typeColor = NeonTheme.neonPurple;
        break;
      case 'hiit':
        typeColor = NeonTheme.neonRed;
        break;
      case 'boxing':
        typeColor = NeonTheme.neonOrange;
        break;
      default:
        typeColor = NeonTheme.neonBlue;
    }

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: statusColor.withOpacity(0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60.w,
                height: 60.w,
                decoration: BoxDecoration(
                  color: typeColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Icon(Icons.fitness_center_rounded, color: typeColor, size: 28.sp),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      type.toString().toUpperCase(),
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: typeColor,
                        letterSpacing: 1.0,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(100.r),
                  border: Border.all(color: statusColor.withOpacity(0.4), width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, color: statusColor, size: 14.sp),
                    SizedBox(width: 6.w),
                    Text(
                      status.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w800,
                        color: statusColor,
                        letterSpacing: 1.0,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Icon(Icons.person_rounded, size: 16.sp, color: NeonTheme.textSecondary),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  trainer,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: NeonTheme.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Icon(Icons.calendar_today_rounded, size: 16.sp, color: NeonTheme.textSecondary),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  date.isNotEmpty ? '$date ΓÇó $startTime' : 'No date set',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: NeonTheme.textSecondary,
                  ),
                ),
              ),
              Icon(Icons.people_rounded, size: 16.sp, color: NeonTheme.textSecondary),
              SizedBox(width: 6.w),
              Text(
                '$attendees/$capacity',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: attendees >= capacity ? NeonTheme.neonRed : NeonTheme.neonGreen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

