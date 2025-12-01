import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/widgets/glass_widgets.dart';

class MassageBookingPage extends StatefulWidget {
  const MassageBookingPage({super.key});

  @override
  State<MassageBookingPage> createState() => _MassageBookingPageState();
}

class _MassageBookingPageState extends State<MassageBookingPage> {
  String? _selectedService;
  DateTime? _selectedDate;
  String? _selectedTimeSlot;
  String? _selectedTherapist;

  final List<Map<String, dynamic>> _services = [
    {
      'id': 'deep_tissue',
      'name': 'Deep Tissue Massage',
      'duration': '60 min',
      'price': 1200,
      'description': 'Targets deep muscle layers to relieve chronic pain',
      'icon': Icons.spa,
    },
    {
      'id': 'swedish',
      'name': 'Swedish Massage',
      'duration': '60 min',
      'price': 1000,
      'description': 'Relaxing full-body massage with gentle pressure',
      'icon': Icons.self_improvement,
    },
    {
      'id': 'sports',
      'name': 'Sports Massage',
      'duration': '45 min',
      'price': 1500,
      'description': 'Designed for athletes and active individuals',
      'icon': Icons.fitness_center,
    },
    {
      'id': 'aromatherapy',
      'name': 'Aromatherapy Massage',
      'duration': '75 min',
      'price': 1800,
      'description': 'Essential oils for relaxation and healing',
      'icon': Icons.local_florist,
    },
  ];

  final List<Map<String, String>> _therapists = [
    {'id': 'therapist_001', 'name': 'Lisa Chen', 'specialization': 'Deep Tissue & Sports'},
    {'id': 'therapist_002', 'name': 'Maria Garcia', 'specialization': 'Swedish & Aromatherapy'},
    {'id': 'therapist_003', 'name': 'Any Available', 'specialization': 'All Services'},
  ];

  final List<String> _timeSlots = [
    '10:00 AM', '11:00 AM', '12:00 PM', '1:00 PM',
    '2:00 PM', '3:00 PM', '4:00 PM', '5:00 PM', '6:00 PM',
  ];

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Book Massage Service',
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
            // Service Selection
            Text('Select Service', style: AppTheme.headlineMedium.copyWith(fontWeight: FontWeight.bold)),
            SizedBox(height: 16.h),
            ...List.generate(_services.length, (index) {
              final service = _services[index];
              final isSelected = _selectedService == service['id'];
              return Container(
                margin: EdgeInsets.only(bottom: 16.h),
                decoration: BoxDecoration(
                  color: AppTheme.pureWhite,
                  borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                  border: Border.all(
                    color: isSelected ? AppTheme.accentColor : Colors.transparent,
                    width: 2.w,
                  ),
                  boxShadow: AppTheme.cardShadow,
                ),
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _selectedService = service['id'];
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
                            color: AppTheme.accentColor.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            service['icon'],
                            size: 32.sp,
                            color: AppTheme.accentColor,
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                service['name'],
                                style: AppTheme.titleMedium.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                service['description'],
                                style: AppTheme.bodySmall.copyWith(
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Row(
                                children: [
                                  Icon(Icons.access_time, size: 16.sp, color: AppTheme.textSecondary),
                                  SizedBox(width: 4.w),
                                  Text(
                                    service['duration'],
                                    style: AppTheme.bodySmall,
                                  ),
                                  SizedBox(width: 16.w),
                                  Icon(Icons.currency_rupee, size: 16.sp, color: AppTheme.success),
                                  Text(
                                    '${service['price']}',
                                    style: AppTheme.bodySmall.copyWith(
                                      color: AppTheme.success,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          Icon(
                            Icons.check_circle,
                            color: AppTheme.accentColor, size: 32.sp,
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            SizedBox(height: 24.h),

            // Therapist Selection
            Text('Select Therapist', style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.w600)),
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: AppTheme.pureWhite,
                borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                boxShadow: AppTheme.cardShadow,
              ),
              child: DropdownButton<String>(
                value: _selectedTherapist,
                hint: const Text('Choose a therapist'),
                isExpanded: true,
                underline: const SizedBox(),
                icon: const Icon(Icons.arrow_drop_down, color: AppTheme.accentColor),
                items: _therapists.map((therapist) {
                  return DropdownMenuItem<String>(
                    value: therapist['id'],
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(therapist['name']!, style: AppTheme.bodyLarge),
                        Text(
                          therapist['specialization']!,
                          style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedTherapist = value;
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
                    const Icon(Icons.calendar_today, color: AppTheme.accentColor),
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
                      gradient: isSelected ? LinearGradient(
                        colors: [AppTheme.accentColor, AppTheme.accentColor.withValues(alpha: 0.8)],
                      ) : null,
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
          onPressed: _canProceed() ? _confirmBooking : null,
          style: ElevatedButton.styleFrom(
            padding: EdgeInsets.symmetric(vertical: 16.h),
            backgroundColor: AppTheme.accentColor,
            foregroundColor: AppTheme.pureWhite,
            disabledBackgroundColor: AppTheme.lightGray,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusFull),
            ),
          ),
          child: Text(
            _selectedService != null
                ? 'Confirm Booking - ₹${_services.firstWhere((s) => s['id'] == _selectedService)['price']}'
                : 'Select a service to continue',
            style: AppTheme.titleMedium.copyWith(
              color: AppTheme.pureWhite,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  bool _canProceed() {
    return _selectedService != null && _selectedDate != null && _selectedTimeSlot != null;
  }

  void _confirmBooking() {
    Get.snackbar(
      'Success!',
      'Your massage session has been booked',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppTheme.success,
      colorText: AppTheme.pureWhite,
      duration: const Duration(seconds: 2),
    );
    Navigator.pop(context);
  }
}

