import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/providers/audit_trail_provider.dart';
class AuditTrailPage extends StatefulWidget {
  const AuditTrailPage({super.key});

  @override
  State<AuditTrailPage> createState() => _AuditTrailPageState();
}

class _AuditTrailPageState extends State<AuditTrailPage> {
  final AuditTrailProvider _provider = AuditTrailProvider();
  String? _entity;
  String? _action;

  @override
  Widget build(BuildContext context) {
    final List<AuditEvent> data = _provider.filter(entity: _entity, action: _action);
    return Scaffold(
      appBar: AppBar(title: const Text('Audit Trail')),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(12.w),
            child: Row(children: <Widget>[
              DropdownButton<String>(
                value: _entity,
                hint: const Text('Entity'),
                items: <DropdownMenuItem<String>>[
                  const DropdownMenuItem<String>(value: null, child: Text('All')),
                  const DropdownMenuItem<String>(value: 'Member', child: Text('Member')),
                  const DropdownMenuItem<String>(value: 'Payment', child: Text('Payment')),
                  const DropdownMenuItem<String>(value: 'Training Plan', child: Text('Training Plan')),
                ],
                onChanged: (String? v) => setState(() => _entity = v),
              ),
              const SizedBox(width: 12.w),
              DropdownButton<String>(
                value: _action,
                hint: const Text('Action'),
                items: <DropdownMenuItem<String>>[
                  const DropdownMenuItem<String>(value: null, child: Text('All')),
                  const DropdownMenuItem<String>(value: 'Create', child: Text('Create')),
                  const DropdownMenuItem<String>(value: 'Update', child: Text('Update')),
                  const DropdownMenuItem<String>(value: 'Delete', child: Text('Delete')),
                ],
                onChanged: (String? v) => setState(() => _action = v),
              ),
            ]),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              itemCount: data.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, int i) {
                final AuditEvent e = data[i];
                return ListTile(
                  title: Text('${e.entity} • ${e.action}'),
                  subtitle: Text('${e.userName} • ${e.timestamp.toLocal()}'),
                  trailing: Text(e.details),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}


