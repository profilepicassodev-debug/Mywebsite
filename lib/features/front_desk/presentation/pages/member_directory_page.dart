import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/providers/member_directory_provider.dart';

class MemberDirectoryPage extends StatefulWidget {
  const MemberDirectoryPage({super.key});

  @override
  State<MemberDirectoryPage> createState() => _MemberDirectoryPageState();
}

class _MemberDirectoryPageState extends State<MemberDirectoryPage> {
  final MemberDirectoryProvider _provider = MemberDirectoryProvider();
  final TextEditingController _q = TextEditingController();
  String _status = 'all';
  String _plan = 'all';

  Future<void> _exportCsv() async {
    final List<MemberDirectoryItem> list = _provider.search(q: _q.text, status: _status, plan: _plan);
    final StringBuffer b = StringBuffer('id,name,status,plan\n');
    for (final MemberDirectoryItem m in list) {
      b.writeln('${m.id},${m.name},${m.status},${m.plan}');
    }
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('CSV Preview'),
        content: SingleChildScrollView(child: Text(b.toString())),
        actions: <Widget>[TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<MemberDirectoryItem> data = _provider.search(q: _q.text, status: _status, plan: _plan);
    return Scaffold(
      appBar: AppBar(title: const Text('Member List'), actions: <Widget>[IconButton(onPressed: _exportCsv, icon: const Icon(Icons.download))]),
      body: Column(children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(12.w),
          child: Row(children: <Widget>[
            Expanded(child: TextField(controller: _q, decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search member'), onChanged: (_) => setState(() {}))),
            const SizedBox(width: 12.w),
            DropdownButton<String>(
              value: _status,
              items: const <DropdownMenuItem<String>>[
                DropdownMenuItem(value: 'all', child: Text('All')),
                DropdownMenuItem(value: 'active', child: Text('Active')),
                DropdownMenuItem(value: 'due', child: Text('Due')),
                DropdownMenuItem(value: 'expired', child: Text('Expired')),
              ],
              onChanged: (String? v) => setState(() => _status = v ?? 'all'),
            ),
            const SizedBox(width: 12.w),
            DropdownButton<String>(
              value: _plan,
              items: const <DropdownMenuItem<String>>[
                DropdownMenuItem(value: 'all', child: Text('All Plans')),
                DropdownMenuItem(value: 'Standard', child: Text('Standard')),
                DropdownMenuItem(value: 'Premium', child: Text('Premium')),
              ],
              onChanged: (String? v) => setState(() => _plan = v ?? 'all'),
            ),
          ]),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.separated(
            itemCount: data.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, int i) {
              final MemberDirectoryItem m = data[i];
              return CheckboxListTile(
                value: false,
                onChanged: (_) {},
                title: Text(m.name),
                subtitle: Text('${m.plan} • ${m.status}'),
              );
            },
          ),
        ),
      ]),
    );
  }
}


