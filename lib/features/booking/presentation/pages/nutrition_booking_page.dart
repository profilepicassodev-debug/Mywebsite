import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class NutritionBookingPage extends StatefulWidget {
  const NutritionBookingPage({super.key});

  @override
  State<NutritionBookingPage> createState() => _NutritionBookingPageState();
}

class _NutritionBookingPageState extends State<NutritionBookingPage> {
  int _currentStep = 0;
  String? _selectedMealPlan;
  DateTime? _selectedStartDate;
  String? _selectedNutritionist;
  final List<String> _selectedDietaryPreferences = [];
  String _selectedGoal = 'Weight Loss';

  final List<Map<String, dynamic>> _mealPlans = [
    {
      'id': 'basic',
      'name': 'Basic Meal Plan',
      'meals': '3 meals/day',
      'price': 5000,
      'duration': '1 month',
      'description': 'Balanced nutrition with 3 main meals',
      'calories': '1500-1800',
      'icon': Icons.restaurant,
    },
    {
      'id': 'premium',
      'name': 'Premium Meal Plan',
      'meals': '5 meals/day',
      'price': 8000,
      'duration': '1 month',
      'description': 'Complete nutrition with 5 balanced meals',
      'calories': '1800-2200',
      'icon': Icons.dinner_dining,
    },
    {
      'id': 'athletic',
      'name': 'Athletic Performance',
      'meals': '6 meals/day',
      'price': 12000,
      'duration': '1 month',
      'description': 'High-protein plan for athletes',
      'calories': '2500-3000',
      'icon': Icons.fitness_center,
    },
    {
      'id': 'custom',
      'name': 'Custom Diet Plan',
      'meals': 'As per requirement',
      'price': 15000,
      'duration': '1 month',
      'description': 'Personalized plan by nutritionist',
      'calories': 'Customized',
      'icon': Icons.star,
    },
  ];

  final List<Map<String, String>> _nutritionists = [
    {'id': 'nutr_001', 'name': 'Dr. Sarah Johnson', 'specialization': 'Weight Management'},
    {'id': 'nutr_002', 'name': 'Dr. Mike Chen', 'specialization': 'Sports Nutrition'},
    {'id': 'nutr_003', 'name': 'Dr. Priya Sharma', 'specialization': 'Clinical Nutrition'},
  ];

  final List<String> _dietaryOptions = [
    'Vegetarian',
    'Vegan',
    'Gluten-Free',
    'Dairy-Free',
    'Keto',
    'Paleo',
    'Low-Carb',
    'High-Protein',
  ];

  final List<String> _goals = [
    'Weight Loss',
    'Weight Gain',
    'Muscle Building',
    'Maintenance',
    'Athletic Performance',
    'General Health',
  ];

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Book Nutrition Plan',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.pureBlack,
      ),
      body: Column(
        children: [
          // Progress Indicator
          Container(
            color: AppTheme.pureWhite,
            padding: EdgeInsets.all(20.w),
            child: Row(
              children: List.generate(3, (index) {
                final isActive = index == _currentStep;
                final isCompleted = index < _currentStep;
                return Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 4.h,
                          decoration: BoxDecoration(
                            gradient: isCompleted || isActive
                                ? LinearGradient(
                                    colors: [AppTheme.secondaryColor, AppTheme.secondaryColor.withValues(alpha: 0.7)],
                                  )
                                : null,
                            color: isCompleted || isActive ? null : AppTheme.lightGray,
                            borderRadius: BorderRadius.circular(2.r),
                          ),
                        ),
                      ),
                      if (index < 2) SizedBox(width: 8.w),
                    ],
                  ),
                );
              }),
            ),
          ),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 80.h),
              child: _buildStepContent(),
            ),
          ),

          // Action Buttons
          Container(
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: AppTheme.pureWhite,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.pureBlack.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                if (_currentStep > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        setState(() => _currentStep--);
                      },
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        side: const BorderSide(color: AppTheme.secondaryColor),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                        ),
                      ),
                      child: Text('Back', style: TextStyle(color: AppTheme.secondaryColor)),
                    ),
                  ),
                if (_currentStep > 0) SizedBox(width: 16.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _canProceed() ? _handleNext : null,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      backgroundColor: AppTheme.secondaryColor,
                      foregroundColor: AppTheme.pureWhite,
                      disabledBackgroundColor: AppTheme.lightGray,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                      ),
                    ),
                    child: Text(_currentStep == 2 ? 'Confirm Plan' : 'Next'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildMealPlanSelection();
      case 1:
        return _buildPreferencesSelection();
      case 2:
        return _buildConfirmation();
      default:
        return const SizedBox();
    }
  }

  Widget _buildMealPlanSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Choose Your Meal Plan',
          style: AppTheme.headlineMedium.copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 20.h),
        ...List.generate(_mealPlans.length, (index) {
          final plan = _mealPlans[index];
          final isSelected = _selectedMealPlan == plan['id'];
          return Container(
            margin: EdgeInsets.only(bottom: 16.h),
            decoration: BoxDecoration(
              color: AppTheme.pureWhite,
              borderRadius: BorderRadius.circular(AppTheme.radiusLG),
              border: Border.all(
                color: isSelected ? AppTheme.secondaryColor : Colors.transparent,
                width: 2.w,
              ),
              boxShadow: AppTheme.cardShadow,
            ),
            child: InkWell(
              onTap: () {
                setState(() {
                  _selectedMealPlan = plan['id'];
                });
              },
              borderRadius: BorderRadius.circular(AppTheme.radiusLG),
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Row(
                  children: [
                    Container(
                      width: 60.w,
                      height: 60.h,
                      decoration: BoxDecoration(
                        color: AppTheme.secondaryColor.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        plan['icon'],
                        size: 32.sp,
                        color: AppTheme.secondaryColor,
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            plan['name'],
                            style: AppTheme.titleMedium.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            plan['description'],
                            style: AppTheme.bodySmall.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Wrap(
                            spacing: 12.w,
                            runSpacing: 4.h,
                            children: [
                              _buildInfoChip(Icons.restaurant, plan['meals']),
                              _buildInfoChip(Icons.local_fire_department, plan['calories']),
                              _buildInfoChip(Icons.calendar_today, plan['duration']),
                            ],
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            '₹${plan['price']}/month',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.success,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      Icon(
                        Icons.check_circle,
                        color: AppTheme.secondaryColor, size: 32.sp,
                      ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14.sp, color: AppTheme.textSecondary),
        SizedBox(width: 4.w),
        Text(label, style: AppTheme.bodySmall),
      ],
    );
  }

  Widget _buildPreferencesSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Customize Your Plan',
          style: AppTheme.headlineMedium.copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 20.h),

        // Goal Selection
        Text('Your Goal', style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.w600)),
        SizedBox(height: 12.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: AppTheme.pureWhite,
            borderRadius: BorderRadius.circular(AppTheme.radiusLG),
            boxShadow: AppTheme.cardShadow,
          ),
          child: DropdownButton<String>(
            value: _selectedGoal,
            isExpanded: true,
            underline: const SizedBox(),
            icon: const Icon(Icons.arrow_drop_down, color: AppTheme.secondaryColor),
            items: _goals.map((goal) {
              return DropdownMenuItem<String>(
                value: goal,
                child: Text(goal, style: AppTheme.bodyLarge),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedGoal = value!;
              });
            },
          ),
        ),

        SizedBox(height: 24.h),

        // Nutritionist Selection
        Text('Select Nutritionist', style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.w600)),
        SizedBox(height: 12.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: AppTheme.pureWhite,
            borderRadius: BorderRadius.circular(AppTheme.radiusLG),
            boxShadow: AppTheme.cardShadow,
          ),
          child: DropdownButton<String>(
            value: _selectedNutritionist,
            hint: const Text('Choose a nutritionist'),
            isExpanded: true,
            underline: const SizedBox(),
            icon: const Icon(Icons.arrow_drop_down, color: AppTheme.secondaryColor),
            items: _nutritionists.map((nutr) {
              return DropdownMenuItem<String>(
                value: nutr['id'],
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(nutr['name']!, style: AppTheme.bodyLarge),
                    Text(
                      nutr['specialization']!,
                      style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedNutritionist = value;
              });
            },
          ),
        ),

        SizedBox(height: 24.h),

        // Dietary Preferences
        Text('Dietary Preferences', style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.w600)),
        SizedBox(height: 12.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: _dietaryOptions.map((option) {
            final isSelected = _selectedDietaryPreferences.contains(option);
            return InkWell(
              onTap: () {
                setState(() {
                  if (isSelected) {
                    _selectedDietaryPreferences.remove(option);
                  } else {
                    _selectedDietaryPreferences.add(option);
                  }
                });
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? LinearGradient(
                          colors: [AppTheme.secondaryColor, AppTheme.secondaryColor.withValues(alpha: 0.8)],
                        )
                      : null,
                  color: isSelected ? null : AppTheme.pureWhite,
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                  border: Border.all(
                    color: isSelected ? Colors.transparent : AppTheme.lightGray,
                  ),
                  boxShadow: isSelected ? AppTheme.cardShadow : null,
                ),
                child: Text(
                  option,
                  style: AppTheme.bodyMedium.copyWith(
                    color: isSelected ? AppTheme.pureWhite : AppTheme.textPrimary,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ),
            );
          }).toList(),
        ),

        SizedBox(height: 24.h),

        // Start Date
        Text('Start Date', style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.w600)),
        SizedBox(height: 12.h),
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: AppTheme.pureWhite,
            borderRadius: BorderRadius.circular(AppTheme.radiusLG),
            boxShadow: AppTheme.cardShadow,
          ),
          child: InkWell(
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 90)),
              );
              if (date != null) {
                setState(() {
                  _selectedStartDate = date;
                });
              }
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _selectedStartDate != null
                      ? '${_selectedStartDate!.day}/${_selectedStartDate!.month}/${_selectedStartDate!.year}'
                      : 'Choose start date',
                  style: AppTheme.bodyLarge,
                ),
                const Icon(Icons.calendar_today, color: AppTheme.secondaryColor),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConfirmation() {
    final plan = _mealPlans.firstWhere((p) => p['id'] == _selectedMealPlan);
    final nutritionist = _nutritionists.firstWhere((n) => n['id'] == _selectedNutritionist);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Confirm Your Plan',
          style: AppTheme.headlineMedium.copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 20.h),

        // Plan Summary
        Container(
          padding: EdgeInsets.all(20.w),
          decoration: BoxDecoration(
            color: AppTheme.pureWhite,
            borderRadius: BorderRadius.circular(AppTheme.radiusLG),
            boxShadow: AppTheme.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSummaryRow('Plan', plan['name']),
              const Divider(height: 24),
              _buildSummaryRow('Meals per Day', plan['meals']),
              const Divider(height: 24),
              _buildSummaryRow('Calories', plan['calories']),
              const Divider(height: 24),
              _buildSummaryRow('Nutritionist', nutritionist['name']!),
              const Divider(height: 24),
              _buildSummaryRow('Goal', _selectedGoal),
              const Divider(height: 24),
              _buildSummaryRow(
                'Dietary Preferences',
                _selectedDietaryPreferences.isEmpty
                    ? 'None'
                    : _selectedDietaryPreferences.join(', '),
              ),
              const Divider(height: 24),
              _buildSummaryRow(
                'Start Date',
                _selectedStartDate != null
                    ? '${_selectedStartDate!.day}/${_selectedStartDate!.month}/${_selectedStartDate!.year}'
                    : 'N/A',
              ),
              const Divider(height: 24),
              _buildSummaryRow('Duration', plan['duration']),
              const Divider(height: 24),
              _buildSummaryRow('Total Cost', '₹${plan['price']}', isBold: true),
            ],
          ),
        ),

        SizedBox(height: 20.h),

        // Additional Info
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: AppTheme.infoColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppTheme.radiusLG),
            border: Border.all(color: AppTheme.infoColor.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline, color: AppTheme.infoColor),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  'Your nutritionist will contact you within 24 hours to finalize the meal plan',
                  style: AppTheme.bodySmall.copyWith(color: AppTheme.infoColor),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: AppTheme.bodyLarge.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
        ),
        SizedBox(width: 16.w),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTheme.bodyLarge.copyWith(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isBold ? AppTheme.secondaryColor : AppTheme.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  bool _canProceed() {
    switch (_currentStep) {
      case 0:
        return _selectedMealPlan != null;
      case 1:
        return _selectedNutritionist != null && _selectedStartDate != null;
      case 2:
        return true;
      default:
        return false;
    }
  }

  void _handleNext() {
    if (_currentStep < 2) {
      setState(() {
        _currentStep++;
      });
    } else {
      // Confirm plan
      Get.snackbar(
        'Success!',
        'Your nutrition plan has been booked. Our nutritionist will contact you soon.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppTheme.success,
        colorText: AppTheme.pureWhite,
        duration: const Duration(seconds: 3),
      );
      Navigator.pop(context);
    }
  }
}

