import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/premium_card.dart';

class DietPlanCreatorPage extends StatefulWidget {
  const DietPlanCreatorPage({super.key});

  @override
  State<DietPlanCreatorPage> createState() => _DietPlanCreatorPageState();
}

class _DietPlanCreatorPageState extends State<DietPlanCreatorPage> {
  final List<String> _templates = ['Keto', 'Balanced', 'High Protein', 'Low Carb', 'Mediterranean'];
  final List<String> _plan = [];
  final TextEditingController _custom = TextEditingController();
  final TextEditingController _planNameController = TextEditingController();
  bool _loading = false;

  void _add(String item) {
    if (item.trim().isEmpty) return;
    setState(() => _plan.add(item));
    _custom.clear();
  }

  void _remove(int index) {
    setState(() => _plan.removeAt(index));
  }

  Future<void> _save() async {
    if (_plan.isEmpty) {
      Get.snackbar('Error', 'Please add meals to the plan');
      return;
    }
    if (_planNameController.text.isEmpty) {
      Get.snackbar('Error', 'Please enter plan name');
      return;
    }

    setState(() => _loading = true);
    try {
      final response = await api.dietApi.create({
        'name': _planNameController.text,
        'meals': _plan,
        'type': 'custom',
      });

      Get.snackbar('Success', 'Diet plan saved successfully');
      setState(() {
        _plan.clear();
        _planNameController.clear();
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to save diet plan');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.white, size: 24.sp),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Diet Plan Creator',
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          IconButton(
            onPressed: _loading ? null : _save,
            icon: Icon(Icons.save_rounded, color: _loading ? NeonTheme.textSecondary : NeonTheme.neonGreen),
            tooltip: 'Save Plan',
          ),
        ],
      ),
      body: SafeArea(
        child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: NeonTheme.bgCard,
                border: Border(
                  right: BorderSide(color: NeonTheme.bgCardLight, width: 1),
                ),
              ),
              child: ListView(
                padding: EdgeInsets.all(16.w),
                children: [
                  Container(
                    padding: EdgeInsets.all(16.w),
                    margin: EdgeInsets.only(bottom: 16.h),
                    decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonBlue),
                    child: TextFormField(
                      controller: _planNameController,
                      style: TextStyle(color: Colors.white, fontSize: 16.sp),
                      decoration: InputDecoration(
                        labelText: 'Plan Name',
                        labelStyle: TextStyle(color: NeonTheme.textSecondary),
                        hintText: 'Enter plan name',
                        hintStyle: TextStyle(color: NeonTheme.textTertiary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: BorderSide(color: NeonTheme.bgCardLight),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: BorderSide(color: NeonTheme.bgCardLight),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: BorderSide(color: NeonTheme.neonBlue),
                        ),
                      ),
                    ),
                  ),
                  Text(
                    'Templates',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  ..._templates.map((String t) => Container(
                        margin: EdgeInsets.only(bottom: 8.h),
                        decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonPurple),
                        child: ListTile(
                          title: Text(t, style: TextStyle(color: Colors.white, fontSize: 15.sp)),
                          trailing: IconButton(
                            icon: Icon(Icons.add_rounded, color: NeonTheme.neonGreen, size: 20.sp),
                            onPressed: () => _add(t),
                          ),
                        ),
                      )),
                  SizedBox(height: 24.h),
                  Divider(color: NeonTheme.bgCardLight),
                  SizedBox(height: 12.h),
                  Text(
                    'Custom Meal',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Container(
                    decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonBlue),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _custom,
                            style: TextStyle(color: Colors.white, fontSize: 15.sp),
                            decoration: InputDecoration(
                              hintText: 'Add custom meal',
                              hintStyle: TextStyle(color: NeonTheme.textTertiary),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => _add(_custom.text),
                          icon: Icon(Icons.add_rounded, color: NeonTheme.neonGreen),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          VerticalDivider(width: 1.w, color: NeonTheme.bgCardLight),
          Expanded(
            child: Container(
              color: NeonTheme.bgPrimary,
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: NeonTheme.bgCard,
                      border: Border(
                        bottom: BorderSide(color: NeonTheme.bgCardLight, width: 1),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.restaurant_menu_rounded, color: NeonTheme.neonGreen, size: 24.sp),
                        SizedBox(width: 12.w),
                        Text(
                          'Current Plan (${_plan.length} meals)',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _plan.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.restaurant_menu_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                                SizedBox(height: 16.h),
                                Text(
                                  'No meals added',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    color: NeonTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: EdgeInsets.all(16.w),
                            itemCount: _plan.length,
                            itemBuilder: (context, int i) => Container(
                                  margin: EdgeInsets.only(bottom: 12.h),
                                  decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonGreen),
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      backgroundColor: NeonTheme.neonGreen.withOpacity(0.2),
                                      child: Text(
                                        '${i + 1}',
                                        style: TextStyle(color: NeonTheme.neonGreen, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    title: Text(
                                      _plan[i],
                                      style: TextStyle(color: Colors.white, fontSize: 15.sp),
                                    ),
                                    trailing: IconButton(
                                      icon: Icon(Icons.delete_rounded, color: NeonTheme.neonRed),
                                      onPressed: () => _remove(i),
                                    ),
                                  ),
                                ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _custom.dispose();
    _planNameController.dispose();
    super.dispose();
  }
}
