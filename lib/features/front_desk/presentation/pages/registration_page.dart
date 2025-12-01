import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  String _plan = 'Standard';
  DateTime _joinDate = DateTime.now();

  Future<void> _pickJoinDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _joinDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _joinDate = picked);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Member registered')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'New Registration',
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
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 80.h), // Added bottom padding
          children: <Widget>[
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Full Name'),
              validator: (String? v) => (v == null || v.trim().length < 3) ? 'Enter valid name' : null,
            ),
            SizedBox(height: 12.h),
            TextFormField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
              validator: (String? v) => (v == null || !v.contains('@')) ? 'Enter valid email' : null,
            ),
            SizedBox(height: 12.h),
            TextFormField(
              controller: _phone,
              decoration: const InputDecoration(labelText: 'Phone'),
              keyboardType: TextInputType.phone,
              validator: (String? v) => (v == null || v.length < 8) ? 'Enter valid phone' : null,
            ),
            SizedBox(height: 12.h),
            DropdownButtonFormField<String>(
              initialValue: _plan,
              decoration: const InputDecoration(labelText: 'Plan'),
              icon: const Icon(Icons.arrow_drop_down, color: AppTheme.primaryBlue),
              items: const <DropdownMenuItem<String>>[
                DropdownMenuItem<String>(value: 'Standard', child: Text('Standard')),
                DropdownMenuItem<String>(value: 'Premium', child: Text('Premium')),
              ],
              onChanged: (String? v) => setState(() => _plan = v ?? 'Standard'),
            ),
            SizedBox(height: 12.h),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Join Date', style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.w600)),
              subtitle: Text('${_joinDate.toLocal()}'),
              trailing: IconButton(icon: const Icon(Icons.date_range, color: AppTheme.primaryBlue), onPressed: _pickJoinDate),
            ),
            SizedBox(height: 24.h),
            ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                backgroundColor: AppTheme.primaryBlue,
                foregroundColor: AppTheme.pureWhite,
              ),
              child: const Text('Register Member'),
            ),
          ],
        ),
      ),
    );
  }
}


