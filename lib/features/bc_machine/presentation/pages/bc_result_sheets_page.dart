import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class BCResultSheetsPage extends StatefulWidget {
  const BCResultSheetsPage({super.key});

  @override
  State<BCResultSheetsPage> createState() => _BCResultSheetsPageState();
}

class _BCResultSheetsPageState extends State<BCResultSheetsPage> {
  final List<Map<String, dynamic>> _results = [
    {
      'id': 1,
      'date': DateTime(2025, 1, 16, 9, 17, 5),
      'weight': 75.5,
      'bodyFat': 18.5,
      'muscleMass': 58.2,
      'bmr': 1650,
      'bodyWater': 55.3,
      'boneMass': 3.2,
      'visceralFat': 8,
      'metabolicAge': 32,
      'editable': true,
    },
    {
      'id': 2,
      'date': DateTime(2024, 12, 24, 20, 37, 8),
      'weight': 76.8,
      'bodyFat': 19.2,
      'muscleMass': 57.5,
      'bmr': 1625,
      'bodyWater': 54.8,
      'boneMass': 3.1,
      'visceralFat': 9,
      'metabolicAge': 34,
      'editable': true,
    },
    {
      'id': 3,
      'date': DateTime(2025, 2, 4, 19, 28, 47),
      'weight': 74.2,
      'bodyFat': 17.8,
      'muscleMass': 59.0,
      'bmr': 1680,
      'bodyWater': 56.1,
      'boneMass': 3.3,
      'visceralFat': 7,
      'metabolicAge': 30,
      'editable': true,
    },
    {
      'id': 4,
      'date': DateTime(2025, 2, 6, 19, 10, 1),
      'weight': 73.9,
      'bodyFat': 17.5,
      'muscleMass': 59.3,
      'bmr': 1695,
      'bodyWater': 56.5,
      'boneMass': 3.4,
      'visceralFat': 6,
      'metabolicAge': 29,
      'editable': true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    // Sort by date descending
    _results.sort((a, b) => (b['date'] as DateTime).compareTo(a['date'] as DateTime));
    
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'BC Machine Result Sheets',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.pureBlack,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: _showInfoDialog,
            tooltip: 'Information',
          ),
        ],
      ),
      body: _results.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 80.h),
              itemCount: _results.length,
              itemBuilder: (context, index) {
                final result = _results[index];
                return _buildResultCard(result, index);
              },
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assessment, size: 80.sp, color: Colors.grey.shade300),
          SizedBox(height: 16.h),
          Text(
            'No Results Yet',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 18.sp, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8.h),
          Text(
            'Your BC Machine results will appear here',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 14.sp),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(Map<String, dynamic> result, int index) {
    final date = result['date'] as DateTime;
    final isLatest = index == 0;
    
    return Card(
      margin: EdgeInsets.only(bottom: 16),
      elevation: isLatest ? 4 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: isLatest ? const BorderSide(color: AppTheme.primary, width: 2) : BorderSide.none,
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: isLatest ? AppTheme.primary.withValues(alpha: 0.1) : Colors.grey.shade50,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 20.sp,
                  color: isLatest ? AppTheme.primary : Colors.grey,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat('MMMM d, yyyy').format(date),
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: isLatest ? AppTheme.primary : Colors.black87,
                        ),
                      ),
                      Text(
                        DateFormat('h:mm:ss a').format(date),
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 12.sp),
                      ),
                    ],
                  ),
                ),
                if (isLatest)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Text('Latest', style: TextStyle(color: Colors.white, fontSize: 12.sp, fontWeight: FontWeight.bold),
                    ),
                  ),
                IconButton(
                  icon: Icon(Icons.edit, size: 20.sp),
                  onPressed: () => _editResult(result),
                  tooltip: 'Edit',
                  color: AppTheme.primary,
                ),
              ],
            ),
          ),
          
          // Metrics
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              children: [
                // Weight & Body Fat
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricTile(
                        'Weight',
                        '${result['weight']} kg',
                        Icons.monitor_weight,
                        Colors.blue,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: _buildMetricTile(
                        'Body Fat',
                        '${result['bodyFat']}%',
                        Icons.opacity,
                        Colors.orange,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                
                // Muscle Mass & BMR
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricTile(
                        'Muscle Mass',
                        '${result['muscleMass']} kg',
                        Icons.fitness_center,
                        Colors.green,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: _buildMetricTile(
                        'BMR',
                        '${result['bmr']} kcal',
                        Icons.local_fire_department,
                        Colors.red,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                
                // Body Water & Bone Mass
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricTile(
                        'Body Water',
                        '${result['bodyWater']}%',
                        Icons.water_drop,
                        Colors.cyan,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: _buildMetricTile(
                        'Bone Mass',
                        '${result['boneMass']} kg',
                        Icons.accessibility,
                        Colors.purple,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                
                // Visceral Fat & Metabolic Age
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricTile(
                        'Visceral Fat',
                        '${result['visceralFat']}',
                        Icons.circle,
                        Colors.amber,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: _buildMetricTile(
                        'Metabolic Age',
                        '${result['metabolicAge']} yrs',
                        Icons.cake,
                        Colors.pink,
                      ),
                    ),
                  ],
                ),
                
                SizedBox(height: 16.h),
                
                // Actions
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _viewDetailedReport(result),
                        icon: Icon(Icons.visibility, size: 18.sp),
                        label: const Text('View Details'),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _downloadPDF(result),
                        icon: Icon(Icons.download, size: 18.sp),
                        label: const Text('Download'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTile(String label, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20.sp),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 11.sp),
                ),
                Text(
                  value,
                  style: TextStyle(
                    color: color,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _editResult(Map<String, dynamic> result) {
    final weightController = TextEditingController(text: result['weight'].toString());
    final bodyFatController = TextEditingController(text: result['bodyFat'].toString());
    final muscleMassController = TextEditingController(text: result['muscleMass'].toString());
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Result'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: weightController,
                decoration: const InputDecoration(
                  labelText: 'Weight (kg)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: bodyFatController,
                decoration: const InputDecoration(
                  labelText: 'Body Fat (%)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: muscleMassController,
                decoration: const InputDecoration(
                  labelText: 'Muscle Mass (kg)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                result['weight'] = double.tryParse(weightController.text) ?? result['weight'];
                result['bodyFat'] = double.tryParse(bodyFatController.text) ?? result['bodyFat'];
                result['muscleMass'] = double.tryParse(muscleMassController.text) ?? result['muscleMass'];
              });
              Navigator.pop(context);
              Get.snackbar('Success', 'Result updated successfully', backgroundColor: Colors.green.withValues(alpha: 0.2));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _viewDetailedReport(Map<String, dynamic> result) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.9,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: EdgeInsets.all(20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Text('Detailed Body Composition Report', style: TextStyle(fontSize: 22.sp, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    DateFormat('MMMM d, yyyy • h:mm a').format(result['date']),
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  SizedBox(height: 24.h),
                  
                  _buildDetailedMetric('Weight', '${result['weight']} kg', 
                    'Your total body weight', Colors.blue),
                  _buildDetailedMetric('Body Fat Percentage', '${result['bodyFat']}%', 
                    'Percentage of body weight that is fat', Colors.orange),
                  _buildDetailedMetric('Muscle Mass', '${result['muscleMass']} kg', 
                    'Total muscle weight in your body', Colors.green),
                  _buildDetailedMetric('Basal Metabolic Rate', '${result['bmr']} kcal', 
                    'Calories burned at rest per day', Colors.red),
                  _buildDetailedMetric('Body Water', '${result['bodyWater']}%', 
                    'Percentage of body weight that is water', Colors.cyan),
                  _buildDetailedMetric('Bone Mass', '${result['boneMass']} kg', 
                    'Estimated bone mineral weight', Colors.purple),
                  _buildDetailedMetric('Visceral Fat Level', '${result['visceralFat']}', 
                    'Fat around internal organs (1-12 healthy, 13-59 excess)', Colors.amber),
                  _buildDetailedMetric('Metabolic Age', '${result['metabolicAge']} years', 
                    'Age your metabolism corresponds to', Colors.pink),
                  
                  SizedBox(height: 24.h),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _downloadPDF(result);
                      },
                      icon: const Icon(Icons.download),
                      label: const Text('Download Full Report'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.all(16.w),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailedMetric(String title, String value, String description, Color color) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4.w,
                height: 40.h,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      value,
                      style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: color),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            description,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12.sp),
          ),
        ],
      ),
    );
  }

  void _downloadPDF(Map<String, dynamic> result) {
    Get.snackbar(
      'Downloading',
      'BC Machine result sheet is being downloaded...',
      icon: Icon(Icons.download, color: Colors.white),
      backgroundColor: AppTheme.primary,
      colorText: Colors.white,
    );
  }

  void _showInfoDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About BC Machine'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Body Composition Analysis',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp),
              ),
              SizedBox(height: 12.h),
              Text(
                'The BC Machine provides comprehensive body composition measurements including:',
              ),
              SizedBox(height: 8.h),
              Text('• Total body weight'),
              Text('• Body fat percentage'),
              Text('• Muscle mass'),
              Text('• Basal metabolic rate (BMR)'),
              Text('• Body water percentage'),
              Text('• Bone mass'),
              Text('• Visceral fat level'),
              Text('• Metabolic age'),
              SizedBox(height: 12.h),
              Text(
                'Regular tracking helps monitor your fitness progress and adjust your training and nutrition plans accordingly.',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

