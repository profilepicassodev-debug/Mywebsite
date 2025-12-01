import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class TrainingPlanBuilderPage extends StatefulWidget {
  const TrainingPlanBuilderPage({super.key});

  @override
  State<TrainingPlanBuilderPage> createState() => _TrainingPlanBuilderPageState();
}

class _TrainingPlanBuilderPageState extends State<TrainingPlanBuilderPage> {
  final List<String> _exercises = <String>['Squat', 'Bench Press', 'Deadlift', 'Pull-ups', 'Plank'];
  final List<String> _plan = <String>[];
  final TextEditingController _custom = TextEditingController();

  void _add(String name) {
    if (name.trim().isEmpty) return;
    setState(() => _plan.add(name));
  }

  void _save() {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Training plan saved')));
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Training Plan Builder',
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
            icon: Icon(Icons.save, color: AppTheme.pureBlack)
          )
        ],
      ),
      body: Row(
        children: <Widget>[
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 80.h), // Added bottom padding
              children: <Widget>[
                const Text('Templates'),
                SizedBox(height: 8.h),
                ..._exercises.map((String e) => ListTile(
                      title: Text(e),
                      trailing: IconButton(icon: const Icon(Icons.add), onPressed: () => _add(e)),
                    )),
                const Divider(),
                const Text('Custom Exercise'),
                Row(children: <Widget>[
                  Expanded(child: TextField(controller: _custom, decoration: const InputDecoration(hintText: 'Enter name'))),
                  IconButton(onPressed: () => _add(_custom.text), icon: const Icon(Icons.add)),
                ])
              ],
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 80.h), // Added bottom padding
              itemCount: _plan.length,
              itemBuilder: (_, int i) => ListTile(title: Text(_plan[i])),
            ),
          )
        ],
      ),
    );
  }
}


