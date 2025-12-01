import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/widgets/glass_widgets.dart';

class PersonalTrainerBookingPage extends StatefulWidget {
  const PersonalTrainerBookingPage({super.key});

  @override
  State<PersonalTrainerBookingPage> createState() => _PersonalTrainerBookingPageState();
}

class _PersonalTrainerBookingPageState extends State<PersonalTrainerBookingPage> with TickerProviderStateMixin {
  int _currentStep = 0;
  String? _selectedTrainer;
  DateTime? _selectedDate;
  String? _selectedTimeSlot;
  String _selectedDuration = '60';

  final List<Map<String, dynamic>> _trainers = [
    {
      'id': 'trainer_001',
      'name': 'John Smith',
      'specialization': 'Strength Training',
      'rating': 4.8,
      'experience': '8 years',
      'imagePath': 'assets/images/man-training-gym-side-view.jpg',
      'availability': 'High',
    },
    {
      'id': 'trainer_002',
      'name': 'Sarah Johnson',
      'specialization': 'HIIT & Cardio',
      'rating': 4.9,
      'experience': '6 years',
      'imagePath': 'assets/images/woman-training-gym.jpg',
      'availability': 'Medium',
    },
    {
      'id': 'trainer_003',
      'name': 'Mike Davis',
      'specialization': 'Yoga & Flexibility',
      'rating': 4.7,
      'experience': '10 years',
      'imagePath': 'assets/images/man-training-with-machine-medium-shot.jpg',
      'availability': 'Low',
    },
  ];

  final List<String> _timeSlots = [
    '6:00 AM', '7:00 AM', '8:00 AM', '9:00 AM', '10:00 AM', '11:00 AM',
    '12:00 PM', '1:00 PM', '2:00 PM', '3:00 PM', '4:00 PM', '5:00 PM',
    '6:00 PM', '7:00 PM', '8:00 PM',
  ];

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Book Personal Trainer',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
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
                                ? AppTheme.primaryGradient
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
              padding: EdgeInsets.all(20.w),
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
                        side: const BorderSide(color: AppTheme.primaryBlue),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                        ),
                      ),
                      child: Text('Back', style: TextStyle(color: AppTheme.primaryBlue)),
                    ),
                  ),
                if (_currentStep > 0) SizedBox(width: 16.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _canProceed() ? _handleNext : null,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      backgroundColor: AppTheme.primaryBlue,
                      foregroundColor: AppTheme.pureWhite,
                      disabledBackgroundColor: AppTheme.lightGray,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                      ),
                    ),
                    child: Text(_currentStep == 2 ? 'Confirm Booking' : 'Next'),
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
        return _buildTrainerSelection();
      case 1:
        return _buildDateTimeSelection();
      case 2:
        return _buildConfirmation();
      default:
        return const SizedBox();
    }
  }

  Widget _buildTrainerSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Your Trainer',
          style: AppTheme.headlineMedium.copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 20.h),
        ...List.generate(_trainers.length, (index) {
          final trainer = _trainers[index];
          final isSelected = _selectedTrainer == trainer['id'];
          return Container(
            margin: EdgeInsets.only(bottom: 16.h),
            decoration: BoxDecoration(
              color: AppTheme.pureWhite,
              borderRadius: BorderRadius.circular(AppTheme.radiusLG),
              border: Border.all(
                color: isSelected ? AppTheme.primaryBlue : Colors.transparent,
                width: 2.w,
              ),
              boxShadow: AppTheme.cardShadow,
            ),
            child: InkWell(
              onTap: () {
                setState(() {
                  _selectedTrainer = trainer['id'];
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
                        shape: BoxShape.circle,
                        image: DecorationImage(
                          image: AssetImage(trainer['imagePath']),
                          fit: BoxFit.cover,
                        ),
                        border: Border.all(
                          color: AppTheme.primaryBlue,
                          width: 2.w,
                        ),
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            trainer['name'],
                            style: AppTheme.titleMedium.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            trainer['specialization'],
                            style: AppTheme.bodyMedium.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Row(
                            children: [
                              Icon(Icons.star, size: 16.sp, color: Colors.amber),
                              SizedBox(width: 4.w),
                              Text(
                                '${trainer['rating']}',
                                style: AppTheme.bodySmall,
                              ),
                              SizedBox(width: 16.w),
                              Icon(Icons.schedule, size: 16.sp, color: AppTheme.textSecondary),
                              SizedBox(width: 4.w),
                              Text(
                                trainer['experience'],
                                style: AppTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      Icon(
                        Icons.check_circle,
                        color: AppTheme.primaryBlue, size: 32.sp,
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

  Widget _buildDateTimeSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Date & Time',
          style: AppTheme.headlineMedium.copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 20.h),

        // Duration Selection
        Text('Session Duration', style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.w600)),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: _buildDurationChip('30', '30 min'),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _buildDurationChip('60', '60 min'),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _buildDurationChip('90', '90 min'),
            ),
          ],
        ),
        SizedBox(height: 24.h),

        // Date Selection
        Text('Select Date', style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.w600)),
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
                  _selectedDate = date;
                });
              }
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _selectedDate != null
                      ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                      : 'Choose a date',
                  style: AppTheme.bodyLarge,
                ),
                const Icon(Icons.calendar_today, color: AppTheme.primaryBlue),
              ],
            ),
          ),
        ),
        SizedBox(height: 24.h),

        // Time Slot Selection
        Text('Select Time Slot', style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.w600)),
        SizedBox(height: 12.h),
        Wrap(
          spacing: 12.w,
          runSpacing: 12.h,
          children: _timeSlots.map((slot) {
            final isSelected = _selectedTimeSlot == slot;
            return InkWell(
              onTap: () {
                setState(() {
                  _selectedTimeSlot = slot;
                });
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                decoration: BoxDecoration(
                  gradient: isSelected ? AppTheme.primaryGradient : null,
                  color: isSelected ? null : AppTheme.pureWhite,
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                  border: Border.all(
                    color: isSelected ? Colors.transparent : AppTheme.lightGray,
                  ),
                  boxShadow: isSelected ? AppTheme.cardShadow : null,
                ),
                child: Text(
                  slot,
                  style: AppTheme.bodyMedium.copyWith(
                    color: isSelected ? AppTheme.pureWhite : AppTheme.textPrimary,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDurationChip(String value, String label) {
    final isSelected = _selectedDuration == value;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedDuration = value;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        decoration: BoxDecoration(
          gradient: isSelected ? AppTheme.primaryGradient : null,
          color: isSelected ? null : AppTheme.pureWhite,
          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
          border: Border.all(
            color: isSelected ? Colors.transparent : AppTheme.lightGray,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppTheme.bodyMedium.copyWith(
            color: isSelected ? AppTheme.pureWhite : AppTheme.textPrimary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildConfirmation() {
    final trainer = _trainers.firstWhere((t) => t['id'] == _selectedTrainer);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Confirm Your Booking',
          style: AppTheme.headlineMedium.copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 20.h),

        // Booking Summary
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
              _buildSummaryRow('Trainer', trainer['name']),
              const Divider(height: 24),
              _buildSummaryRow('Specialization', trainer['specialization']),
              const Divider(height: 24),
              _buildSummaryRow('Date', _selectedDate != null
                  ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                  : 'N/A'),
              const Divider(height: 24),
              _buildSummaryRow('Time', _selectedTimeSlot ?? 'N/A'),
              const Divider(height: 24),
              _buildSummaryRow('Duration', '$_selectedDuration minutes'),
              const Divider(height: 24),
              _buildSummaryRow('Cost', '₹${int.parse(_selectedDuration) * 10}', isBold: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTheme.bodyLarge.copyWith(
            color: AppTheme.textSecondary,
          ),
        ),
        Text(
          value,
          style: AppTheme.bodyLarge.copyWith(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: isBold ? AppTheme.primaryBlue : AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }

  bool _canProceed() {
    switch (_currentStep) {
      case 0:
        return _selectedTrainer != null;
      case 1:
        return _selectedDate != null && _selectedTimeSlot != null;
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
      // Confirm booking
      Get.snackbar(
        'Success!',
        'Your personal training session has been booked',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppTheme.success,
        colorText: AppTheme.pureWhite,
        duration: const Duration(seconds: 2),
      );
      Navigator.pop(context);
    }
  }
}

