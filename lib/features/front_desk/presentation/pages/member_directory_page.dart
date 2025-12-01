import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/providers/member_directory_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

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
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Member List',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.pureBlack,
        actions: <Widget>[
          IconButton(
            onPressed: _exportCsv, 
            icon: Icon(Icons.download, color: AppTheme.pureBlack)
          )
        ],
      ),
      body: Column(children: <Widget>[
        Padding(
          padding: EdgeInsets.all(12.w),
          child: Row(children: <Widget>[
            Expanded(child: TextField(controller: _q, decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search member'), onChanged: (_) => setState(() {}))),
            SizedBox(width: 12.w),
            DropdownButton<String>(
              value: _status,
              icon: const Icon(Icons.arrow_drop_down, color: AppTheme.primaryBlue),
              items: const <DropdownMenuItem<String>>[
                DropdownMenuItem<String>(value: 'all', child: Text('All')),
                DropdownMenuItem<String>(value: 'active', child: Text('Active')),
                DropdownMenuItem<String>(value: 'due', child: Text('Due')),
                DropdownMenuItem<String>(value: 'expired', child: Text('Expired')),
              ],
              onChanged: (String? v) => setState(() => _status = v ?? 'all'),
            ),
            SizedBox(width: 12.w),
            DropdownButton<String>(
              value: _plan,
              icon: const Icon(Icons.arrow_drop_down, color: AppTheme.primaryBlue),
              items: const <DropdownMenuItem<String>>[
                DropdownMenuItem<String>(value: 'all', child: Text('All Plans')),
                DropdownMenuItem<String>(value: 'Standard', child: Text('Standard')),
                DropdownMenuItem<String>(value: 'Premium', child: Text('Premium')),
              ],
              onChanged: (String? v) => setState(() => _plan = v ?? 'all'),
            ),
          ]),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.only(bottom: 80.h), // Added bottom padding
            itemCount: data.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, int i) {
              final MemberDirectoryItem m = data[i];
              return CheckboxListTile(
                value: false,
                onChanged: (_) {},
                activeColor: AppTheme.primaryBlue,
                title: Text(m.name, style: AppTheme.bodyLarge),
                subtitle: Text('${m.plan} • ${m.status}', style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary)),
                secondary: Icon(Icons.person, color: AppTheme.primaryBlue, size: 20.sp),
              );
            },
          ),
        ),
      ]),
    );
  }
}


