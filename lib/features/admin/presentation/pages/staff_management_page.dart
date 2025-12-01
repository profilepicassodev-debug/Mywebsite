import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/providers/staff_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class _AddStaffDialog extends StatefulWidget {
  const _AddStaffDialog();

  @override
  State<_AddStaffDialog> createState() => _AddStaffDialogState();
}

class _AddStaffDialogState extends State<_AddStaffDialog> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  StaffRole _role = StaffRole.trainer;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Staff'),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TextField(
            decoration: InputDecoration(
              labelText: 'Name',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
            controller: _name
          ),
          SizedBox(height: 16.h),
          TextField(
            decoration: InputDecoration(
              labelText: 'Email',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
            controller: _email
          ),
          DropdownButton<StaffRole>(
            value: _role,
            items: StaffRole.values
                .map((StaffRole r) => DropdownMenuItem<StaffRole>(value: r, child: Text(r.name)))
                .toList(),
            onChanged: (StaffRole? v) => setState(() => _role = v ?? StaffRole.trainer),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final StaffMember m = StaffMember(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              name: _name.text,
              email: _email.text,
              role: _role,
            );
            Navigator.pop(context, m);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryBlue,
            foregroundColor: AppTheme.pureWhite,
          ),
          child: const Text('Add'),
        ),
      ],
    );
  }
}

class StaffManagementPage extends StatefulWidget {
  const StaffManagementPage({super.key});

  @override
  State<StaffManagementPage> createState() => _StaffManagementPageState();
}

class _StaffManagementPageState extends State<StaffManagementPage> {
  final StaffProvider _provider = StaffProvider();

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Staff Management',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.pureBlack,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: AppTheme.pureWhite,
        onPressed: () async {
          final StaffMember? created = await showDialog<StaffMember>(
            context: context,
            builder: (BuildContext _) => const _AddStaffDialog(),
          );
          if (created != null) {
            setState(() => _provider.addStaff(created));
          }
        },
        child: const Icon(Icons.add),
      ),
      body: ListView.separated(
        padding: EdgeInsets.all(16.w),
        itemBuilder: (BuildContext _, int i) {
          final StaffMember s = _provider.staff[i];
          return ListTile(
            leading: CircleAvatar(child: Text(s.name.isNotEmpty ? s.name[0] : '?')),
            title: Text(s.name),
            subtitle: Text('${s.email} • ${s.role.name}${s.active ? '' : ' • inactive'}'),
            trailing: Wrap(spacing: 8, children: <Widget>[
              IconButton(
                icon: const Icon(Icons.person_add_alt_1),
                tooltip: 'Assign member',
                onPressed: () => _provider.assignMember(s.id, 'member-demo'),
              ),
              IconButton(
                icon: const Icon(Icons.person_remove_alt_1),
                tooltip: 'Revoke member',
                onPressed: () => _provider.revokeMember(s.id, 'member-demo'),
              ),
              Switch(
                value: s.active,
                onChanged: (bool v) => setState(() => _provider.updateActive(s.id, v)),
              ),
            ]),
          );
        },
        separatorBuilder: (_, __) => const Divider(),
        itemCount: _provider.staff.length,
      ),
    );
  }
}


