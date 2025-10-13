import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
    return Scaffold(
      appBar: AppBar(title: const Text('Booking Desks')),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(children: <Widget>[
              const Text('Service:'),
              SizedBox(width: 12.w),
              DropdownButton<String>(
                value: _service,
                items: const <DropdownMenuItem<String>>[
                  DropdownMenuItem(value: 'Massage', child: Text('Massage')),
                  DropdownMenuItem(value: 'Swimming', child: Text('Swimming')),
                ],
                onChanged: (String? v) => setState(() => _service = v ?? 'Massage'),
              ),
            ]),
            SizedBox(height: 16.h),
            const Text('Availability'),
            SizedBox(height: 8.h),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: 3.2),
                itemCount: _slots.length,
                itemBuilder: (_, int i) {
                  final String t = _slots[i];
                  final bool isBooked = _booked.contains(t);
                  return ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isBooked ? Colors.grey : null,
                    ),
                    onPressed: isBooked
                        ? null
                        : () {
                            setState(() => _booked.add(t));
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Booked $_service at $t')));
                          },
                    child: Text(t),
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


