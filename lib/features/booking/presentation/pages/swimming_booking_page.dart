import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/widgets/glass_widgets.dart';

class SwimmingBookingPage extends StatefulWidget {
  const SwimmingBookingPage({super.key});

  @override
  State<SwimmingBookingPage> createState() => _SwimmingBookingPageState();
}

class _SwimmingBookingPageState extends State<SwimmingBookingPage> {
  DateTime? _selectedDate;
  String? _selectedTimeSlot;
  String _selectedLane = 'Any Available';
  int _numberOfPeople = 1;

  final List<String> _timeSlots = [
    '6:00 AM - 7:00 AM',
    '7:00 AM - 8:00 AM',
    '8:00 AM - 9:00 AM',
    '9:00 AM - 10:00 AM',
    '10:00 AM - 11:00 AM',
    '11:00 AM - 12:00 PM',
    '12:00 PM - 1:00 PM',
    '4:00 PM - 5:00 PM',
    '5:00 PM - 6:00 PM',
    '6:00 PM - 7:00 PM',
    '7:00 PM - 8:00 PM',
  ];

  final List<String> _lanes = [
    'Any Available',
    'Lane 1 - Beginner',
    'Lane 2 - Intermediate',
    'Lane 3 - Advanced',
    'Lane 4 - Lap Swimming',
  ];

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Book Swimming Pool',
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
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 80.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Pool Info Card
            Container(
              padding: EdgeInsets.all(20.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.infoColor.withValues(alpha: 0.1), AppTheme.primaryBlue.withValues(alpha: 0.05)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                border: Border.all(color: AppTheme.infoColor.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: AppTheme.infoColor.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.pool, color: AppTheme.infoColor, size: 32.sp),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Olympic Size Pool',
                          style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          '50m • 4 Lanes • Heated',
                          style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 24.h),

            // Number of People
            Text('Number of People', style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.w600)),
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: AppTheme.pureWhite,
                borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: _numberOfPeople > 1
                        ? () {
                            setState(() {
                              _numberOfPeople--;
                            });
                          }
                        : null,
                    icon: Icon(Icons.remove_circle_outline),
                    color: AppTheme.primaryBlue,
                    iconSize: 32.sp,
                  ),
                  Text(
                    '$_numberOfPeople',
                    style: AppTheme.headlineMedium.copyWith(fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    onPressed: _numberOfPeople < 4
                        ? () {
                            setState(() {
                              _numberOfPeople++;
                            });
                          }
                        : null,
                    icon: const Icon(Icons.add_circle_outline),
                    color: AppTheme.primaryBlue,
                    iconSize: 32.sp,
                  ),
                ],
              ),
            ),

            SizedBox(height: 24.h),

            // Lane Selection
            Text('Preferred Lane', style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.w600)),
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: AppTheme.pureWhite,
                borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                boxShadow: AppTheme.cardShadow,
              ),
              child: DropdownButton<String>(
                value: _selectedLane,
                isExpanded: true,
                underline: const SizedBox(),
                icon: const Icon(Icons.arrow_drop_down, color: AppTheme.primaryBlue),
                items: _lanes.map((lane) {
                  return DropdownMenuItem<String>(
                    value: lane,
                    child: Text(lane, style: AppTheme.bodyLarge),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedLane = value!;
                  });
                },
              ),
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
                    lastDate: DateTime.now().add(const Duration(days: 30)),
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
                    const Icon(Icons.calendar_today, color: AppTheme.infoColor),
                  ],
                ),
              ),
            ),

            SizedBox(height: 24.h),

            // Time Slot Selection
            Text('Select Time Slot', style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.w600)),
            SizedBox(height: 12.h),
            ...List.generate(_timeSlots.length, (index) {
              final slot = _timeSlots[index];
              final isSelected = _selectedTimeSlot == slot;
              final isAvailable = index % 3 != 2; // Mock availability

              return Container(
                margin: EdgeInsets.only(bottom: 12.h),
                decoration: BoxDecoration(
                  color: AppTheme.pureWhite,
                  borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                  border: Border.all(
                    color: isSelected ? AppTheme.infoColor : Colors.transparent,
                    width: 2.w,
                  ),
                  boxShadow: AppTheme.cardShadow,
                ),
                child: InkWell(
                  onTap: isAvailable
                      ? () {
                          setState(() {
                            _selectedTimeSlot = slot;
                          });
                        }
                      : null,
                  borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              color: isAvailable ? AppTheme.infoColor : AppTheme.lightGray,
                              size: 24.sp,
                            ),
                            SizedBox(width: 12.w),
                            Text(
                              slot,
                              style: AppTheme.bodyLarge.copyWith(
                                color: isAvailable ? AppTheme.textPrimary : AppTheme.lightGray,
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                          decoration: BoxDecoration(
                            color: isAvailable
                                ? AppTheme.success.withValues(alpha: 0.1)
                                : AppTheme.error.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                          ),
                          child: Text(
                            isAvailable ? 'Available' : 'Full',
                            style: AppTheme.bodySmall.copyWith(
                              color: isAvailable ? AppTheme.success : AppTheme.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            SizedBox(height: 32.h),
          ],
        ),
      ),
      bottomNavigationBar: Container(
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
        child: ElevatedButton(
          onPressed: _selectedDate != null && _selectedTimeSlot != null
              ? _confirmBooking
              : null,
          style: ElevatedButton.styleFrom(
            padding: EdgeInsets.symmetric(vertical: 16.h),
            backgroundColor: AppTheme.infoColor,
            foregroundColor: AppTheme.pureWhite,
            disabledBackgroundColor: AppTheme.lightGray,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusFull),
            ),
          ),
          child: Text(
            'Confirm Booking - ₹${_numberOfPeople * 150}',
            style: AppTheme.titleMedium.copyWith(
              color: AppTheme.pureWhite,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  void _confirmBooking() {
    Get.snackbar(
      'Success!',
      'Your swimming pool session has been booked',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppTheme.success,
      colorText: AppTheme.pureWhite,
      duration: const Duration(seconds: 2),
    );
    Navigator.pop(context);
  }
}

