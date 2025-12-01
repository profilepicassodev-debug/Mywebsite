import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/providers/system_config_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';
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
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'System Configuration',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.pureWhite,
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 80.h), // Added bottom padding
        children: <Widget>[
          Text(
            'WhatsApp Template',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          SizedBox(height: 8.h),
          TextField(
            controller: _wa,
            maxLines: 3,
            decoration: InputDecoration(
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
              contentPadding: EdgeInsets.all(12.w),
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            'SPIVI Deep Link',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          SizedBox(height: 8.h),
          TextField(
            controller: _spivi,
            decoration: InputDecoration(
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
              contentPadding: EdgeInsets.all(12.w),
            ),
          ),
          SizedBox(height: 16.h),
          Row(children: <Widget>[
            Expanded(child: Text(
              'Absentee days threshold',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            )),
            DropdownButton<int>(
              value: _days,
              items: const <DropdownMenuItem<int>>[
                DropdownMenuItem<int>(value: 2, child: Text('2')),
                DropdownMenuItem<int>(value: 3, child: Text('3')),
                DropdownMenuItem<int>(value: 4, child: Text('4')),
                DropdownMenuItem<int>(value: 5, child: Text('5')),
              ],
              onChanged: (int? v) => setState(() => _days = v ?? 3),
            ),
          ]),
          SizedBox(height: 24.h),
          ElevatedButton(
            onPressed: () {
              _provider.updateWhatsappTemplate(_wa.text);
              _provider.updateSpiviLink(_spivi.text);
              _provider.updateAbsenteeDays(_days);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Settings saved successfully',
                    style: TextStyle(color: AppTheme.pureWhite, fontSize: 14.sp)),
                  backgroundColor: AppTheme.successColor,
                )
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
              foregroundColor: AppTheme.pureWhite,
              padding: EdgeInsets.symmetric(vertical: 12.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
            child: Text('Save', style: TextStyle(fontSize: 16.sp)),
          ),
        ],
      ),
    );
  }
}


