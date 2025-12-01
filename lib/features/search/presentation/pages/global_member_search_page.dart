import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/providers/member_directory_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';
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
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Member Directory',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.pureBlack,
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
            itemCount: results.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, int i) {
              final MemberDirectoryItem m = results[i];
              return ListTile(
                title: Text(m.name, style: AppTheme.bodyLarge),
                subtitle: Text('${m.plan} • ${m.status}', style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary)),
                trailing: Icon(Icons.chevron_right, color: AppTheme.mediumGray),
              );
            },
          ),
        )
      ]),
    );
  }
}


