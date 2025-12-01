import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class BookingDesksPage extends StatefulWidget {
  const BookingDesksPage({super.key});

  @override
  State<BookingDesksPage> createState() => _BookingDesksPageState();
}

class _BookingDesksPageState extends State<BookingDesksPage> {
  String _service = 'Massage';
  final List<String> _slots = <String>['08:00', '09:00', '10:00', '11:00', '12:00', '17:00', '18:00'];
  final Set<String> _booked = <String>{'10:00'};

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Booking Desks',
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
      body: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 80.h), // Added bottom padding
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(children: <Widget>[
              Text('Service:', style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.w600)),
              SizedBox(width: 12.w),
              DropdownButton<String>(
                value: _service,
                isExpanded: false,
                underline: const SizedBox(),
                icon: const Icon(Icons.arrow_drop_down, color: AppTheme.primaryBlue),
                items: <String>['Massage', 'Swimming']
                    .map((s) => DropdownMenuItem<String>(
                          value: s,
                          child: Text(s, style: AppTheme.bodyLarge),
                        ))
                    .toList(),
                onChanged: (String? v) => setState(() => _service = v ?? 'Massage'),
              ),
            ]),
            SizedBox(height: 16.h),
            Text('Availability', style: AppTheme.headlineMedium.copyWith(fontWeight: FontWeight.bold)),
            SizedBox(height: 8.h),
            Expanded(
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 8.h,
                  crossAxisSpacing: 8.w,
                  childAspectRatio: 3.2,
                ),
                itemCount: _slots.length,
                itemBuilder: (_, int i) {
                  final String t = _slots[i];
                  final bool isBooked = _booked.contains(t);
                  return ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      backgroundColor: isBooked ? AppTheme.lightGray : AppTheme.primaryBlue,
                      foregroundColor: AppTheme.pureWhite,
                      disabledBackgroundColor: AppTheme.lightGray,
                    ),
                    onPressed: isBooked
                        ? null
                        : () {
                            setState(() => _booked.add(t));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: AppTheme.success,
                                content: Text(
                                  'Booked $_service at $t',
                                  style: const TextStyle(color: AppTheme.pureWhite),
                                ),
                              ),
                            );
                          },
                    child: Text(
                      t,
                      style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.w600),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}


