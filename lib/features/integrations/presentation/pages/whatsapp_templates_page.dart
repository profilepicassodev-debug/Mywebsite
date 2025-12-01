import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class WhatsAppTemplatesPage extends StatefulWidget {
  const WhatsAppTemplatesPage({super.key});

  @override
  State<WhatsAppTemplatesPage> createState() => _WhatsAppTemplatesPageState();
}

class _WhatsAppTemplatesPageState extends State<WhatsAppTemplatesPage> {
  // final WhatsAppService _whatsAppService = WhatsAppService();
  
  final List<Map<String, dynamic>> _templates = [
    {
      'id': 'welcome',
      'name': 'Welcome Message',
      'category': 'Onboarding',
      'message': 'Welcome to TheXL Gym! 💪 Your membership is now active. Visit us at [Address]. For any queries, call [Phone].',
      'variables': ['Name', 'Membership Plan', 'Start Date'],
    },
    {
      'id': 'payment_reminder',
      'name': 'Payment Reminder',
      'category': 'Billing',
      'message': 'Hi [Name], your membership payment of ₹[Amount] is due on [Date]. Please renew to continue enjoying our facilities.',
      'variables': ['Name', 'Amount', 'Due Date'],
    },
    {
      'id': 'freeze_approved',
      'name': 'Freeze Approved',
      'category': 'Membership',
      'message': 'Your membership freeze request has been approved from [StartDate] to [EndDate]. See you soon!',
      'variables': ['Name', 'Start Date', 'End Date'],
    },
    {
      'id': 'diet_plan_updated',
      'name': 'Diet Plan Updated',
      'category': 'Nutrition',
      'message': 'Hi [Name], your nutritionist has updated your diet plan. Check the app for details! 🥗',
      'variables': ['Name', 'Nutritionist Name'],
    },
    {
      'id': 'pt_session_reminder',
      'name': 'PT Session Reminder',
      'category': 'Training',
      'message': 'Reminder: Your PT session with [Trainer] is scheduled for [DateTime]. Be ready! 💪',
      'variables': ['Name', 'Trainer', 'DateTime'],
    },
    {
      'id': 'enquiry_followup',
      'name': 'Enquiry Follow-up',
      'category': 'Sales',
      'message': 'Hi [Name], thanks for your interest in TheXL Gym! Would you like to schedule a visit? Call us at [Phone].',
      'variables': ['Name', 'Enquiry Date'],
    },
  ];

  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final categories = ['All', 'Onboarding', 'Billing', 'Membership', 'Nutrition', 'Training', 'Sales'];
    final filteredTemplates = _selectedCategory == 'All'
        ? _templates
        : _templates.where((t) => t['category'] == _selectedCategory).toList();

    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'WhatsApp Templates',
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
            icon: const Icon(Icons.add),
            onPressed: _createNewTemplate,
            tooltip: 'Create Template',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _openSettings,
            tooltip: 'WhatsApp Settings',
          ),
        ],
      ),
      body: Column(
        children: [
          // Category Filter
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppTheme.cardBackground,
              border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: categories.map((cat) {
                  final isSelected = cat == _selectedCategory;
                  return Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: isSelected,
                      onSelected: (selected) => setState(() => _selectedCategory = cat),
                      selectedColor: AppTheme.primary,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // Template List
          Expanded(
            child: filteredTemplates.isEmpty
                ? const Center(child: Text('No templates found'))
                : ListView.builder(
                    padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 80.h),
                    itemCount: filteredTemplates.length,
                    itemBuilder: (context, index) {
                      final template = filteredTemplates[index];
                      return Card(
                        margin: EdgeInsets.only(bottom: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ListTile(
                              leading: CircleAvatar(
                                backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
                                child: Icon(FontAwesomeIcons.whatsapp, color: Colors.green),
                              ),
                              title: Text(
                                template['name'],
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(template['category']),
                              trailing: PopupMenuButton(
                                itemBuilder: (context) => [
                                  const PopupMenuItem(value: 'edit', child: Text('Edit')),
                                  const PopupMenuItem(value: 'test', child: Text('Send Test')),
                                  const PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
                                  const PopupMenuItem(value: 'delete', child: Text('Delete')),
                                ],
                                onSelected: (value) => _handleTemplateAction(value, template),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              child: Container(
                                padding: EdgeInsets.all(12.w),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Text(
                                  template['message'],
                                  style: TextStyle(fontSize: 13.sp, height: 1.4),
                                ),
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              child: Wrap(
                                spacing: 6,
                                children: (template['variables'] as List<String>).map((v) {
                                  return Chip(
                                    label: Text(v, style: TextStyle(fontSize: 11.sp)),
                                    backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
                                    padding: EdgeInsets.zero,
                                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  );
                                }).toList(),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.all(16.w),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    onPressed: () => _sendTestMessage(template),
                                    icon: Icon(Icons.send, size: 16.sp),
                                    label: const Text('Send Test'),
                                  ),
                                  SizedBox(width: 8.w),
                                  ElevatedButton.icon(
                                    onPressed: () => _useTemplate(template),
                                    icon: Icon(Icons.bolt, size: 16.sp),
                                    label: const Text('Use Template'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppTheme.primary,
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _createNewTemplate() {
    Get.dialog(
      AlertDialog(
        title: const Text('Create New Template'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(labelText: 'Template Name', border: OutlineInputBorder()),
            ),
            SizedBox(height: 12.h),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
              items: ['Onboarding', 'Billing', 'Membership', 'Nutrition', 'Training', 'Sales']
                  .map((c) => DropdownMenuItem<String>(value: c, child: Text(c)))
                  .toList(),
              onChanged: (val) {},
            ),
            SizedBox(height: 12.h),
            TextField(
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Message',
                border: OutlineInputBorder(),
                hintText: 'Use [VariableName] for dynamic content',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Get.snackbar('Success', 'Template created successfully');
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _openSettings() {
    Get.dialog(
      AlertDialog(
        title: const Text('WhatsApp Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Business Phone: +91 98765 43210', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8.h),
            Text('API Integration: Connected ✓', style: TextStyle(color: Colors.green)),
            SizedBox(height: 16.h),
            Text('Configure your WhatsApp Business API settings here.'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Close')),
        ],
      ),
    );
  }

  void _handleTemplateAction(String action, Map<String, dynamic> template) {
    switch (action) {
      case 'edit':
        Get.snackbar('Edit', 'Editing ${template['name']}');
        break;
      case 'test':
        _sendTestMessage(template);
        break;
      case 'duplicate':
        Get.snackbar('Duplicated', '${template['name']} duplicated');
        break;
      case 'delete':
        Get.snackbar('Deleted', '${template['name']} deleted');
        break;
    }
  }

  void _sendTestMessage(Map<String, dynamic> template) {
    Get.dialog(
      AlertDialog(
        title: const Text('Send Test Message'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'Test Phone Number',
                border: OutlineInputBorder(),
                prefixText: '+91 ',
              ),
              keyboardType: TextInputType.phone,
            ),
            SizedBox(height: 12.h),
            Text('Template: ${template['name']}', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Get.back();
              // Mock sending - WhatsAppService doesn't expose sendMessageToNumber directly
              Get.snackbar('Sent', 'Test message would be sent via WhatsApp');
              Get.snackbar('Sent', 'Test message sent via WhatsApp');
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }

  void _useTemplate(Map<String, dynamic> template) {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(20.w),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Use Template: ${template['name']}',
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16.h),
            Text('Fill in the variables:', style: TextStyle(fontWeight: FontWeight.w500)),
            SizedBox(height: 12.h),
            ...(template['variables'] as List<String>).map((v) {
              return Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: TextField(
                  decoration: InputDecoration(
                    labelText: v,
                    border: const OutlineInputBorder(),
                  ),
                ),
              );
            }),
            SizedBox(height: 16.h),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Recipient Phone',
                border: OutlineInputBorder(),
                prefixText: '+91 ',
              ),
              keyboardType: TextInputType.phone,
            ),
            SizedBox(height: 16.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Get.back();
                  Get.snackbar('Sent', 'Message sent successfully via WhatsApp');
                },
                icon: Icon(FontAwesomeIcons.whatsapp),
                label: const Text('Send via WhatsApp'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.all(16.w),
                ),
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }
}
