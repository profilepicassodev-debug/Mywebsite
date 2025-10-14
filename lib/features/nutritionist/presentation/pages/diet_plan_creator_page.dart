import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_theme.dart';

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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diet Plan Creator'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: AppTheme.pureWhite,
        actions: <Widget>[
          IconButton(
            onPressed: _save, 
            icon: const Icon(Icons.save, color: Colors.white)
          )
        ],
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Row(children: <Widget>[
        Expanded(
          child: ListView(
            padding: EdgeInsets.all(16.w),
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
            padding: EdgeInsets.all(16.w),
            itemCount: _plan.length,
            itemBuilder: (_, int i) => ListTile(title: Text(_plan[i])),
          ),
        )
      ]),
    );
  }
}


