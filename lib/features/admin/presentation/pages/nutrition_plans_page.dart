import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class NutritionPlansPage extends StatefulWidget {
  const NutritionPlansPage({super.key});

  @override
  State<NutritionPlansPage> createState() => _NutritionPlansPageState();
}

class _NutritionPlansPageState extends State<NutritionPlansPage> {
  List<Map<String, dynamic>> _plans = [];
  bool _loading = true;
  String _searchTerm = '';
  String _statusFilter = 'all';
  String _goalFilter = 'all';
  Map<String, dynamic>? _editingPlan;
  bool _showModal = false;
  String? _expandedPlanId;
  bool _isBulkAction = false;
  List<String> _selectedPlans = [];
  bool _isProcessing = false;

  final List<Map<String, String>> _mealTypes = [
    {'value': 'breakfast', 'label': 'Breakfast'},
    {'value': 'morning_snack', 'label': 'Morning Snack'},
    {'value': 'lunch', 'label': 'Lunch'},
    {'value': 'afternoon_snack', 'label': 'Afternoon Snack'},
    {'value': 'dinner', 'label': 'Dinner'},
    {'value': 'pre_workout', 'label': 'Pre-Workout'},
    {'value': 'post_workout', 'label': 'Post-Workout'},
    {'value': 'other', 'label': 'Other'},
  ];

  final List<Map<String, String>> _goals = [
    {'value': 'weight_loss', 'label': 'Weight Loss'},
    {'value': 'muscle_gain', 'label': 'Muscle Gain'},
    {'value': 'maintenance', 'label': 'Maintenance'},
    {'value': 'endurance', 'label': 'Endurance'},
    {'value': 'other', 'label': 'Other'},
  ];

  @override
  void initState() {
    super.initState();
    _fetchPlans();
  }

  Future<void> _fetchPlans() async {
    setState(() => _loading = true);
    try {
      final response = await api.nutritionPlansApi.getAll();
      List<Map<String, dynamic>> plansList = [];

      if (response is List) {
        plansList = List<Map<String, dynamic>>.from(
          response.map((e) => e as Map<String, dynamic>),
        );
      } else if (response is Map) {
        final responseMap = response as Map<String, dynamic>;
        final responseData = responseMap['data'];
        if (responseData is List) {
          plansList = (responseData as List).map<Map<String, dynamic>>((e) => e as Map<String, dynamic>).toList();
        }
      }

      setState(() => _plans = plansList);
    } catch (e) {
      Get.snackbar('Error', 'Failed to load nutrition plans: ${e.toString()}');
    } finally {
      setState(() => _loading = false);
    }
  }

  List<Map<String, dynamic>> get _filteredPlans {
    var filtered = _plans;

    if (_searchTerm.isNotEmpty) {
      filtered = filtered.where((plan) {
        final title = (plan['title'] ?? plan['name'] ?? '').toString().toLowerCase();
        final desc = (plan['description'] ?? '').toString().toLowerCase();
        final query = _searchTerm.toLowerCase();
        return title.contains(query) || desc.contains(query);
      }).toList();
    }

    if (_statusFilter != 'all') {
      filtered = filtered.where((plan) {
        return (plan['status'] ?? '').toString().toLowerCase() == _statusFilter.toLowerCase();
      }).toList();
    }

    if (_goalFilter != 'all') {
      filtered = filtered.where((plan) {
        return (plan['goal'] ?? '').toString().toLowerCase() == _goalFilter.toLowerCase();
      }).toList();
    }

    return filtered;
  }

  String _getGoalLabel(String? goal) {
    if (goal == null) return 'Unknown';
    final found = _goals.firstWhere(
      (g) => g['value'] == goal,
      orElse: () => {'value': goal, 'label': goal},
    );
    return found['label'] ?? goal;
  }

  Widget _buildStatusBadge(String? status) {
    Color color;
    String label;

    switch (status?.toLowerCase()) {
      case 'active':
        color = Colors.green;
        label = 'Active';
        break;
      case 'inactive':
        color = Colors.grey;
        label = 'Inactive';
        break;
      case 'draft':
        color = Colors.orange;
        label = 'Draft';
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

  Future<void> _handleDelete(String id) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('Confirm Delete', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Are you sure you want to delete this nutrition plan? This action cannot be undone.',
          style: TextStyle(color: Colors.white70),
        ),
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
        await api.nutritionPlansApi.delete(id);
        Get.snackbar('Success', 'Nutrition plan deleted',
            backgroundColor: Colors.green, colorText: Colors.white);
        _fetchPlans();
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
          'Nutrition Plans',
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: [
          if (_isBulkAction)
            Row(
              children: [
                Text(
                  '${_selectedPlans.length} selected',
                  style: TextStyle(color: Colors.white, fontSize: 14.sp),
                ),
                SizedBox(width: 8.w),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _selectedPlans = [];
                      _isBulkAction = false;
                    });
                  },
                  child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
                ),
              ],
            )
          else
            IconButton(
              icon: const Icon(Icons.add, color: Colors.white),
              onPressed: () {
                setState(() {
                  _editingPlan = null;
                  _showModal = true;
                });
              },
            ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) {
              if (value == 'bulk') {
                setState(() => _isBulkAction = true);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'bulk', child: Text('Bulk Actions')),
            ],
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
                            hintText: 'Search nutrition plans...',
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
                              child: DropdownButtonFormField<String>(
                                value: _statusFilter,
                                decoration: InputDecoration(
                                  labelText: 'Status',
                                  labelStyle: const TextStyle(color: Colors.white70),
                                  filled: true,
                                  fillColor: Colors.grey[900],
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                                dropdownColor: Colors.grey[900],
                                style: const TextStyle(color: Colors.white),
                                items: ['all', 'active', 'inactive', 'draft']
                                    .map((status) => DropdownMenuItem(
                                          value: status,
                                          child: Text(status.toUpperCase()),
                                        ))
                                    .toList(),
                                onChanged: (value) {
                                  setState(() => _statusFilter = value ?? 'all');
                                },
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: _goalFilter,
                                decoration: InputDecoration(
                                  labelText: 'Goal',
                                  labelStyle: const TextStyle(color: Colors.white70),
                                  filled: true,
                                  fillColor: Colors.grey[900],
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                                dropdownColor: Colors.grey[900],
                                style: const TextStyle(color: Colors.white),
                                items: [
                                  {'value': 'all', 'label': 'All Goals'},
                                  ..._goals,
                                ].map((goal) => DropdownMenuItem(
                                      value: goal['value'],
                                      child: Text(goal['label'] ?? ''),
                                    )).toList(),
                                onChanged: (value) {
                                  setState(() => _goalFilter = value ?? 'all');
                                },
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          '${_filteredPlans.length} nutrition plans found',
                          style: TextStyle(color: Colors.white70, fontSize: 14.sp),
                        ),
                      ],
                    ),
                  ),
                ),

                // List
                Expanded(
                  child: _filteredPlans.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.restaurant_menu, size: 64.sp, color: Colors.white54),
                              SizedBox(height: 16.h),
                              Text(
                                'No nutrition plans found',
                                style: TextStyle(color: Colors.white54, fontSize: 16.sp),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                _searchTerm.isNotEmpty ||
                                        _statusFilter != 'all' ||
                                        _goalFilter != 'all'
                                    ? 'Try adjusting your search or filter criteria.'
                                    : 'Get started by creating a new nutrition plan.',
                                style: TextStyle(color: Colors.white38, fontSize: 14.sp),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.all(16.w),
                          itemCount: _filteredPlans.length,
                          itemBuilder: (context, index) {
                            final plan = _filteredPlans[index];
                            final planId = plan['id']?.toString() ?? '';
                            final isExpanded = _expandedPlanId == planId;
                            final isSelected = _selectedPlans.contains(planId);

                            return PremiumCard(
                              margin: EdgeInsets.only(bottom: 12.h),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: EdgeInsets.all(16.w),
                                    child: Row(
                                      children: [
                                        if (_isBulkAction)
                                          Checkbox(
                                            value: isSelected,
                                            onChanged: (value) {
                                              setState(() {
                                                if (value == true) {
                                                  _selectedPlans.add(planId);
                                                } else {
                                                  _selectedPlans.remove(planId);
                                                }
                                              });
                                            },
                                          ),
                                        Icon(Icons.restaurant_menu,
                                            color: NeonTheme.neonBlue, size: 24.sp),
                                        SizedBox(width: 12.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      plan['title'] ?? plan['name'] ?? 'Untitled',
                                                      style: TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 18.sp,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                  _buildStatusBadge(plan['status']?.toString()),
                                                  SizedBox(width: 8.w),
                                                  Container(
                                                    padding: EdgeInsets.symmetric(
                                                        horizontal: 8.w, vertical: 4.h),
                                                    decoration: BoxDecoration(
                                                      color: Colors.indigo.withOpacity(0.2),
                                                      borderRadius: BorderRadius.circular(8.r),
                                                      border: Border.all(
                                                          color: Colors.indigo, width: 1),
                                                    ),
                                                    child: Text(
                                                      _getGoalLabel(plan['goal']?.toString()),
                                                      style: TextStyle(
                                                        color: Colors.indigo,
                                                        fontSize: 11.sp,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              SizedBox(height: 4.h),
                                              if (plan['description'] != null)
                                                Text(
                                                  plan['description'].toString(),
                                                  style: TextStyle(
                                                    color: Colors.white70,
                                                    fontSize: 14.sp,
                                                  ),
                                                  maxLines: 2,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              SizedBox(height: 8.h),
                                              Row(
                                                children: [
                                                  Icon(Icons.bar_chart, size: 14.sp,
                                                      color: Colors.white54),
                                                  SizedBox(width: 4.w),
                                                  Text(
                                                    '${plan['daily_calories'] ?? plan['dailyCalories'] ?? 0} cal • P: ${plan['protein'] ?? 0}g • C: ${plan['carbs'] ?? 0}g • F: ${plan['fat'] ?? 0}g',
                                                    style: TextStyle(
                                                      color: Colors.white54,
                                                      fontSize: 12.sp,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          icon: Icon(
                                            isExpanded ? Icons.expand_less : Icons.expand_more,
                                            color: Colors.white,
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              _expandedPlanId =
                                                  isExpanded ? null : planId;
                                            });
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isExpanded) ...[
                                    Divider(color: Colors.white24),
                                    Padding(
                                      padding: EdgeInsets.all(16.w),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Meal Plan',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 16.sp,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          SizedBox(height: 12.h),
                                          if (plan['meals'] != null &&
                                              (plan['meals'] as List).isNotEmpty)
                                            ...(plan['meals'] as List).map((meal) {
                                              final mealType = _mealTypes.firstWhere(
                                                (mt) => mt['value'] == meal['type'],
                                                orElse: () => {'label': meal['type'] ?? 'Other'},
                                              );
                                              return Container(
                                                margin: EdgeInsets.only(bottom: 12.h),
                                                padding: EdgeInsets.all(12.w),
                                                decoration: BoxDecoration(
                                                  color: Colors.grey[900],
                                                  borderRadius: BorderRadius.circular(12.r),
                                                  border: Border(
                                                    left: BorderSide(
                                                      color: NeonTheme.neonBlue,
                                                      width: 4,
                                                    ),
                                                  ),
                                                ),
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        Expanded(
                                                          child: Text(
                                                            meal['name'] ?? 'Untitled Meal',
                                                            style: TextStyle(
                                                              color: Colors.white,
                                                              fontSize: 16.sp,
                                                              fontWeight: FontWeight.bold,
                                                            ),
                                                          ),
                                                        ),
                                                        Text(
                                                          mealType['label'] ?? '',
                                                          style: TextStyle(
                                                            color: Colors.white54,
                                                            fontSize: 12.sp,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    if (meal['description'] != null) ...[
                                                      SizedBox(height: 4.h),
                                                      Text(
                                                        meal['description'].toString(),
                                                        style: TextStyle(
                                                          color: Colors.white70,
                                                          fontSize: 12.sp,
                                                        ),
                                                      ),
                                                    ],
                                                    if (meal['ingredients'] != null &&
                                                        (meal['ingredients'] as List).isNotEmpty) ...[
                                                      SizedBox(height: 8.h),
                                                      Text(
                                                        'Ingredients:',
                                                        style: TextStyle(
                                                          color: Colors.white70,
                                                          fontSize: 12.sp,
                                                          fontWeight: FontWeight.bold,
                                                        ),
                                                      ),
                                                      SizedBox(height: 4.h),
                                                      ...(meal['ingredients'] as List).map((ing) {
                                                        return Padding(
                                                          padding: EdgeInsets.only(left: 8.w),
                                                          child: Text(
                                                            '• ${ing['name'] ?? ''} - ${ing['amount'] ?? ''} ${ing['unit'] ?? ''}',
                                                            style: TextStyle(
                                                              color: Colors.white54,
                                                              fontSize: 11.sp,
                                                            ),
                                                          ),
                                                        );
                                                      }),
                                                    ],
                                                  ],
                                                ),
                                              );
                                            }).toList()
                                          else
                                            Text(
                                              'No meals added',
                                              style: TextStyle(
                                                color: Colors.white54,
                                                fontSize: 14.sp,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  Divider(color: Colors.white24),
                                  Padding(
                                    padding: EdgeInsets.all(16.w),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.edit, color: Colors.blue),
                                          onPressed: () {
                                            setState(() {
                                              _editingPlan = plan;
                                              _showModal = true;
                                            });
                                          },
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete, color: Colors.red),
                                          onPressed: () => _handleDelete(planId),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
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
            _editingPlan = null;
            _showModal = true;
          });
        },
        child: const Icon(Icons.add),
      ),
        ),
        if (_showModal) _buildNutritionPlanModal(),
      ],
    );
  }

  Widget _buildNutritionPlanModal() {
    // Form controllers
    final titleController = TextEditingController(
        text: _editingPlan?['title'] ?? _editingPlan?['name'] ?? '');
    final descriptionController =
        TextEditingController(text: _editingPlan?['description'] ?? '');
    final dailyCaloriesController = TextEditingController(
        text: (_editingPlan?['daily_calories'] ?? _editingPlan?['dailyCalories'] ?? '').toString());
    final proteinController =
        TextEditingController(text: (_editingPlan?['protein'] ?? '').toString());
    final carbsController =
        TextEditingController(text: (_editingPlan?['carbs'] ?? '').toString());
    final fatController =
        TextEditingController(text: (_editingPlan?['fat'] ?? '').toString());
    final notesController =
        TextEditingController(text: _editingPlan?['notes'] ?? '');

    String selectedStatus = _editingPlan?['status']?.toString() ?? 'draft';
    String selectedGoal = _editingPlan?['goal']?.toString() ?? 'maintenance';
    List<Map<String, dynamic>> meals = _editingPlan?['meals'] != null
        ? List<Map<String, dynamic>>.from(_editingPlan!['meals'])
        : [
            {
              'name': '',
              'type': 'breakfast',
              'servings': 1,
              'ingredients': [{'name': '', 'amount': ''}]
            }
          ];

    return StatefulBuilder(
      builder: (context, setModalState) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.9),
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
                        _editingPlan == null
                            ? 'Create New Nutrition Plan'
                            : 'Edit Nutrition Plan',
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
                            _editingPlan = null;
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
                        // Title
                        TextField(
                          style: const TextStyle(color: Colors.white),
                          controller: titleController,
                          decoration: InputDecoration(
                            labelText: 'Plan Title *',
                            labelStyle: const TextStyle(color: Colors.white70),
                            filled: true,
                            fillColor: Colors.grey[800],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                        ),
                        SizedBox(height: 16.h),
                        // Goal and Status
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: selectedGoal,
                                decoration: InputDecoration(
                                  labelText: 'Goal *',
                                  labelStyle: const TextStyle(color: Colors.white70),
                                  filled: true,
                                  fillColor: Colors.grey[800],
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                ),
                                dropdownColor: Colors.grey[800],
                                style: const TextStyle(color: Colors.white),
                                items: _goals.map((goal) => DropdownMenuItem(
                                      value: goal['value'],
                                      child: Text(goal['label'] ?? ''),
                                    )).toList(),
                                onChanged: (value) =>
                                    setModalState(() => selectedGoal = value ?? 'maintenance'),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: selectedStatus,
                                decoration: InputDecoration(
                                  labelText: 'Status',
                                  labelStyle: const TextStyle(color: Colors.white70),
                                  filled: true,
                                  fillColor: Colors.grey[800],
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                ),
                                dropdownColor: Colors.grey[800],
                                style: const TextStyle(color: Colors.white),
                                items: ['draft', 'active', 'inactive']
                                    .map((status) => DropdownMenuItem(
                                          value: status,
                                          child: Text(status.toUpperCase()),
                                        ))
                                    .toList(),
                                onChanged: (value) =>
                                    setModalState(() => selectedStatus = value ?? 'draft'),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16.h),
                        // Description
                        TextField(
                          style: const TextStyle(color: Colors.white),
                          controller: descriptionController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            labelText: 'Description',
                            labelStyle: const TextStyle(color: Colors.white70),
                            filled: true,
                            fillColor: Colors.grey[800],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                        ),
                        SizedBox(height: 16.h),
                        // Macros
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                style: const TextStyle(color: Colors.white),
                                controller: dailyCaloriesController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: 'Daily Calories',
                                  labelStyle: const TextStyle(color: Colors.white70),
                                  filled: true,
                                  fillColor: Colors.grey[800],
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: TextField(
                                style: const TextStyle(color: Colors.white),
                                controller: proteinController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: 'Protein (g)',
                                  labelStyle: const TextStyle(color: Colors.white70),
                                  filled: true,
                                  fillColor: Colors.grey[800],
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: TextField(
                                style: const TextStyle(color: Colors.white),
                                controller: carbsController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: 'Carbs (g)',
                                  labelStyle: const TextStyle(color: Colors.white70),
                                  filled: true,
                                  fillColor: Colors.grey[800],
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: TextField(
                                style: const TextStyle(color: Colors.white),
                                controller: fatController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: 'Fat (g)',
                                  labelStyle: const TextStyle(color: Colors.white70),
                                  filled: true,
                                  fillColor: Colors.grey[800],
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 20.h),
                        // Meals Section
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Meals *',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () {
                                setModalState(() {
                                  meals.add({
                                    'name': '',
                                    'type': 'breakfast',
                                    'servings': 1,
                                    'ingredients': [{'name': '', 'amount': ''}]
                                  });
                                });
                              },
                              icon: const Icon(Icons.add, color: Colors.white),
                              label: const Text('Add Meal', style: TextStyle(color: Colors.white)),
                            ),
                          ],
                        ),
                        SizedBox(height: 12.h),
                        // Meals List
                        ...meals.asMap().entries.map((entry) {
                          final mealIndex = entry.key;
                          final meal = entry.value;
                          return Container(
                            margin: EdgeInsets.only(bottom: 16.h),
                            padding: EdgeInsets.all(12.w),
                            decoration: BoxDecoration(
                              color: Colors.grey[800],
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(color: Colors.white24),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Meal ${mealIndex + 1}',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                                      onPressed: () {
                                        setModalState(() {
                                          meals.removeAt(mealIndex);
                                        });
                                      },
                                    ),
                                  ],
                                ),
                                SizedBox(height: 12.h),
                                Row(
                                  children: [
                                    Expanded(
                                      flex: 2,
                                      child: TextField(
                                        style: const TextStyle(color: Colors.white),
                                        decoration: InputDecoration(
                                          labelText: 'Meal Name *',
                                          labelStyle: const TextStyle(color: Colors.white70),
                                          filled: true,
                                          fillColor: Colors.grey[700],
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(8.r),
                                          ),
                                        ),
                                        controller: TextEditingController(
                                            text: meal['name'] ?? ''),
                                        onChanged: (value) {
                                          setModalState(() {
                                            meals[mealIndex]['name'] = value;
                                          });
                                        },
                                      ),
                                    ),
                                    SizedBox(width: 8.w),
                                    Expanded(
                                      child: DropdownButtonFormField<String>(
                                        value: meal['type'] ?? 'breakfast',
                                        decoration: InputDecoration(
                                          labelText: 'Type',
                                          labelStyle: const TextStyle(color: Colors.white70),
                                          filled: true,
                                          fillColor: Colors.grey[700],
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(8.r),
                                          ),
                                        ),
                                        dropdownColor: Colors.grey[800],
                                        style: const TextStyle(color: Colors.white),
                                        items: _mealTypes
                                            .map((mt) => DropdownMenuItem(
                                                  value: mt['value'],
                                                  child: Text(mt['label'] ?? ''),
                                                ))
                                            .toList(),
                                        onChanged: (value) {
                                          setModalState(() {
                                            meals[mealIndex]['type'] = value;
                                          });
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 12.h),
                                // Ingredients
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Ingredients',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        setModalState(() {
                                          if (meals[mealIndex]['ingredients'] == null) {
                                            meals[mealIndex]['ingredients'] = [];
                                          }
                                          meals[mealIndex]['ingredients'].add({
                                            'name': '',
                                            'amount': ''
                                          });
                                        });
                                      },
                                      child: const Text('+ Add',
                                          style: TextStyle(color: Colors.blue)),
                                    ),
                                  ],
                                ),
                                if (meal['ingredients'] != null)
                                  ...(meal['ingredients'] as List).asMap().entries.map((ingEntry) {
                                    final ingIndex = ingEntry.key;
                                    final ingredient = ingEntry.value;
                                    return Padding(
                                      padding: EdgeInsets.only(bottom: 8.h),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: TextField(
                                              style: const TextStyle(color: Colors.white),
                                              decoration: InputDecoration(
                                                hintText: 'Ingredient name',
                                                hintStyle: TextStyle(color: Colors.white54),
                                                filled: true,
                                                fillColor: Colors.grey[700],
                                                border: OutlineInputBorder(
                                                  borderRadius: BorderRadius.circular(8.r),
                                                ),
                                                contentPadding: EdgeInsets.all(8.w),
                                              ),
                                              controller: TextEditingController(
                                                  text: ingredient['name'] ?? ''),
                                              onChanged: (value) {
                                                setModalState(() {
                                                  meals[mealIndex]['ingredients'][ingIndex]
                                                      ['name'] = value;
                                                });
                                              },
                                            ),
                                          ),
                                          SizedBox(width: 8.w),
                                          Expanded(
                                            child: TextField(
                                              style: const TextStyle(color: Colors.white),
                                              decoration: InputDecoration(
                                                hintText: 'Amount',
                                                hintStyle: TextStyle(color: Colors.white54),
                                                filled: true,
                                                fillColor: Colors.grey[700],
                                                border: OutlineInputBorder(
                                                  borderRadius: BorderRadius.circular(8.r),
                                                ),
                                                contentPadding: EdgeInsets.all(8.w),
                                              ),
                                              controller: TextEditingController(
                                                  text: ingredient['amount'] ?? ''),
                                              onChanged: (value) {
                                                setModalState(() {
                                                  meals[mealIndex]['ingredients'][ingIndex]
                                                      ['amount'] = value;
                                                });
                                              },
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete,
                                                color: Colors.red, size: 18),
                                            onPressed: () {
                                              setModalState(() {
                                                meals[mealIndex]['ingredients']
                                                    .removeAt(ingIndex);
                                              });
                                            },
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                              ],
                            ),
                          );
                        }).toList(),
                        SizedBox(height: 20.h),
                        // Notes
                        TextField(
                          style: const TextStyle(color: Colors.white),
                          controller: notesController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            labelText: 'Additional Notes',
                            labelStyle: const TextStyle(color: Colors.white70),
                            filled: true,
                            fillColor: Colors.grey[800],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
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
                                  _editingPlan = null;
                                });
                              },
                              child: const Text('Cancel',
                                  style: TextStyle(color: Colors.white70)),
                            ),
                            SizedBox(width: 12.w),
                            ElevatedButton(
                              onPressed: () async {
                                if (titleController.text.isEmpty) {
                                  Get.snackbar('Error', 'Please enter a plan title');
                                  return;
                                }
                                if (meals.isEmpty) {
                                  Get.snackbar('Error', 'Please add at least one meal');
                                  return;
                                }

                                try {
                                  final data = {
                                    'title': titleController.text,
                                    'description': descriptionController.text,
                                    'status': selectedStatus,
                                    'goal': selectedGoal,
                                    if (dailyCaloriesController.text.isNotEmpty)
                                      'daily_calories':
                                          int.tryParse(dailyCaloriesController.text) ?? 0,
                                    if (proteinController.text.isNotEmpty)
                                      'protein': int.tryParse(proteinController.text) ?? 0,
                                    if (carbsController.text.isNotEmpty)
                                      'carbs': int.tryParse(carbsController.text) ?? 0,
                                    if (fatController.text.isNotEmpty)
                                      'fat': int.tryParse(fatController.text) ?? 0,
                                    'meals': meals,
                                    if (notesController.text.isNotEmpty)
                                      'notes': notesController.text,
                                  };

                                  if (_editingPlan != null) {
                                    await api.nutritionPlansApi.update(
                                        _editingPlan!['id'].toString(), data);
                                    Get.snackbar('Success', 'Nutrition plan updated successfully',
                                        backgroundColor: Colors.green, colorText: Colors.white);
                                  } else {
                                    await api.nutritionPlansApi.create(data);
                                    Get.snackbar('Success', 'Nutrition plan created successfully',
                                        backgroundColor: Colors.green, colorText: Colors.white);
                                  }

                                  setState(() {
                                    _showModal = false;
                                    _editingPlan = null;
                                  });
                                  _fetchPlans();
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

