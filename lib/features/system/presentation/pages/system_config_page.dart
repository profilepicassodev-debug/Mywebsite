import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/providers/system_config_provider.dart';
class SystemConfigPage extends StatefulWidget {
  const SystemConfigPage({super.key});

  @override
  State<SystemConfigPage> createState() => _SystemConfigPageState();
}

class _SystemConfigPageState extends State<SystemConfigPage> {
  final SystemConfigProvider _provider = SystemConfigProvider();
  final TextEditingController _wa = TextEditingController();
  final TextEditingController _spivi = TextEditingController();
  int _days = 3;

  @override
  void initState() {
    super.initState();
    _wa.text = _provider.whatsappTemplate;
    _spivi.text = _provider.spiviDeepLink;
    _days = _provider.absenteeDays;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('System Configuration')),
      body: ListView(
        padding: const EdgeInsets.all(16.w),
        children: <Widget>[
          const Text('WhatsApp Template'),
          TextField(controller: _wa, maxLines: 3),
          const SizedBox(height: 16.h),
          const Text('SPIVI Deep Link'),
          TextField(controller: _spivi),
          const SizedBox(height: 16.h),
          Row(children: <Widget>[
            const Expanded(child: Text('Absentee days threshold')),
            DropdownButton<int>(
              value: _days,
              items: const <DropdownMenuItem<int>>[
                DropdownMenuItem(value: 2, child: Text('2')),
                DropdownMenuItem(value: 3, child: Text('3')),
                DropdownMenuItem(value: 4, child: Text('4')),
                DropdownMenuItem(value: 5, child: Text('5')),
              ],
              onChanged: (int? v) => setState(() => _days = v ?? 3),
            ),
          ]),
          const SizedBox(height: 24.h),
          ElevatedButton(
            onPressed: () {
              _provider.updateWhatsappTemplate(_wa.text);
              _provider.updateSpiviLink(_spivi.text);
              _provider.updateAbsenteeDays(_days);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved')));
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}


