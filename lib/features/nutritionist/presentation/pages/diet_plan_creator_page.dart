import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class DietPlanCreatorPage extends StatefulWidget {
  const DietPlanCreatorPage({super.key});

  @override
  State<DietPlanCreatorPage> createState() => _DietPlanCreatorPageState();
}

class _DietPlanCreatorPageState extends State<DietPlanCreatorPage> {
  final List<String> _templates = <String>['Keto', 'Balanced', 'High Protein'];
  final List<String> _plan = <String>[];
  final TextEditingController _custom = TextEditingController();

  void _add(String item) {
    if (item.trim().isEmpty) return;
    setState(() => _plan.add(item));
  }

  void _save() {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Diet plan saved')));
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Diet Plan Creator',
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
            onPressed: _save, 
            icon: const Icon(Icons.save, color: Colors.white)
          )
        ],
      ),
      body: Row(children: <Widget>[
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 80.h),
            children: <Widget>[
              const Text('Templates'),
              ..._templates.map((String t) => ListTile(title: Text(t), trailing: IconButton(icon: const Icon(Icons.add), onPressed: () => _add(t)))),
              const Divider(),
              const Text('Custom Meal'),
              Row(children: <Widget>[
                Expanded(child: TextField(controller: _custom, decoration: const InputDecoration(hintText: 'Add meal'))),
                IconButton(onPressed: () => _add(_custom.text), icon: const Icon(Icons.add)),
              ])
            ],
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 80.h),
            itemCount: _plan.length,
            itemBuilder: (_, int i) => ListTile(title: Text(_plan[i])),
          ),
        )
      ]),
    );
  }
}


