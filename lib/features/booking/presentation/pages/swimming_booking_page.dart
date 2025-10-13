import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_theme.dart';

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
    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        title: const Text('Book Swimming Pool'),
        backgroundColor: AppTheme.infoColor,
        foregroundColor: AppTheme.pureWhite,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Pool Info Card
            Container(
              padding: const EdgeInsets.all(20),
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
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.infoColor.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.pool, color: AppTheme.infoColor, size: 32),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Olympic Size Pool',
                          style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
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

            const SizedBox(height: 24),

            // Number of People
            Text('Number of People', style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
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
                    icon: const Icon(Icons.remove_circle_outline),
                    color: AppTheme.primaryBlue,
                    iconSize: 32,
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
                    iconSize: 32,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Lane Selection
            Text('Preferred Lane', style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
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
                  return DropdownMenuItem(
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

            const SizedBox(height: 24),

            // Date Selection
            Text('Select Date', style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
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

            const SizedBox(height: 24),

            // Time Slot Selection
            Text('Select Time Slot', style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            ...List.generate(_timeSlots.length, (index) {
              final slot = _timeSlots[index];
              final isSelected = _selectedTimeSlot == slot;
              final isAvailable = index % 3 != 2; // Mock availability

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: AppTheme.pureWhite,
                  borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                  border: Border.all(
                    color: isSelected ? AppTheme.infoColor : Colors.transparent,
                    width: 2,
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
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              color: isAvailable ? AppTheme.infoColor : AppTheme.lightGray,
                              size: 24,
                            ),
                            const SizedBox(width: 12),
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
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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

            const SizedBox(height: 32),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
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
            padding: const EdgeInsets.symmetric(vertical: 16),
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

