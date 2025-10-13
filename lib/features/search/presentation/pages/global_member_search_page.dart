import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/providers/member_directory_provider.dart';
class GlobalMemberSearchPage extends StatefulWidget {
  const GlobalMemberSearchPage({super.key});

  @override
  State<GlobalMemberSearchPage> createState() => _GlobalMemberSearchPageState();
}

class _GlobalMemberSearchPageState extends State<GlobalMemberSearchPage> {
  final MemberDirectoryProvider _provider = MemberDirectoryProvider();
  final TextEditingController _q = TextEditingController();
  String _status = 'all';
  String _plan = 'all';

  @override
  Widget build(BuildContext context) {
    final List<MemberDirectoryItem> results = _provider.search(q: _q.text, status: _status, plan: _plan);
    return Scaffold(
      appBar: AppBar(title: const Text('Member Directory')),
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
            itemCount: results.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, int i) {
              final MemberDirectoryItem m = results[i];
              return ListTile(
                title: Text(m.name),
                subtitle: Text('${m.plan} • ${m.status}'),
                trailing: const Icon(Icons.chevron_right),
              );
            },
          ),
        )
      ]),
    );
  }
}


