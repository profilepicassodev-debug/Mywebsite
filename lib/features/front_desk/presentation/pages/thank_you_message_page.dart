import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

class ThankYouMessagePage extends StatefulWidget {
  const ThankYouMessagePage({super.key});

  @override
  State<ThankYouMessagePage> createState() => _ThankYouMessagePageState();
}

class _ThankYouMessagePageState extends State<ThankYouMessagePage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _messages = [];
  final _formKey = GlobalKey<FormState>();
  final _memberIdController = TextEditingController();
  final _messageController = TextEditingController();
  String _messageType = 'visit'; // visit, birthday, anniversary, festival

  @override
  void initState() {
    super.initState();
    _fetchMessages();
  }

  Future<void> _fetchMessages() async {
    setState(() => _loading = true);
    try {
      final response = await _apiService.get('/front-desk/thank-you-messages');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _messages = List<Map<String, dynamic>>.from(
            data['data'] ?? data ?? [],
          );
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch messages');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _sendMessage() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final response = await _apiService.post(
        '/front-desk/thank-you-messages',
        body: {
          'member_id': _memberIdController.text,
          'message': _messageController.text,
          'message_type': _messageType,
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Thank you message sent');
        setState(() {
          _showForm = false;
          _memberIdController.clear();
          _messageController.clear();
        });
        _fetchMessages();
      } else {
        Get.snackbar('Error', 'Failed to send message');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to send message');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Thank You Messages',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.pureBlack),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: AppTheme.primaryBlue),
            onPressed: () => setState(() => _showForm = !_showForm),
          ),
        ],
      ),
      body: _loading
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Form
                  if (_showForm)
                    GlassCard.strong(
                      padding: EdgeInsets.all(20.w),
                      margin: EdgeInsets.only(bottom: 16.h),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Send Thank You Message',
                              style: AppTheme.titleLarge.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            GlassTextField(
                              label: 'Member ID *',
                              controller: _memberIdController,
                              hintText: 'Enter member ID',
                              prefixIcon: Icons.person,
                            ),
                            SizedBox(height: 16.h),
                            DropdownButtonFormField<String>(
                              value: _messageType,
                              decoration: InputDecoration(
                                labelText: 'Message Type',
                                prefixIcon: Icon(Icons.category),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              items: [
                                DropdownMenuItem(value: 'visit', child: Text('Gym Visit')),
                                DropdownMenuItem(value: 'birthday', child: Text('Birthday')),
                                DropdownMenuItem(value: 'anniversary', child: Text('Anniversary')),
                                DropdownMenuItem(value: 'festival', child: Text('Festival')),
                              ],
                              onChanged: (value) => setState(() => _messageType = value ?? 'visit'),
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Message *',
                              controller: _messageController,
                              hintText: 'Enter thank you message',
                              prefixIcon: Icons.message,
                              maxLines: 4,
                            ),
                            SizedBox(height: 20.h),
                            Row(
                              children: [
                                Expanded(
                                  child: GlassButton.primary(
                                    label: 'Send Message',
                                    onPressed: _sendMessage,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: GlassButton.secondary(
                                    label: 'Cancel',
                                    onPressed: () => setState(() => _showForm = false),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Messages List
                  Text(
                    'Sent Messages',
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (_messages.isEmpty)
                    GlassCard.strong(
                      padding: EdgeInsets.all(40.w),
                      child: Column(
                        children: [
                          Icon(Icons.message_outlined, size: 64.sp, color: AppTheme.mediumGray),
                          SizedBox(height: 16.h),
                          Text(
                            'No messages',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.darkGray,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._messages.map((message) => _buildMessageCard(message)),
                ],
              ),
            ),
    );
  }

  Widget _buildMessageCard(Map<String, dynamic> message) {
    return GlassCard.strong(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.success.withValues(alpha: 0.3),
                      AppTheme.success.withValues(alpha: 0.1),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.thumb_up, color: AppTheme.success, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      message['member_name'] ?? 'Unknown Member',
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'ID: ${message['member_id'] ?? 'N/A'}',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.darkGray,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              GlassBadge(
                label: message['message_type'] ?? 'visit',
                variant: BadgeVariant.info,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(),
          SizedBox(height: 12.h),
          Text(
            message['message'] ?? '',
            style: AppTheme.bodyMedium.copyWith(
              fontSize: 14.sp,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            'Sent: ${message['sent_at'] != null ? DateFormat('dd MMM yyyy HH:mm').format(DateTime.parse(message['sent_at'])) : 'N/A'}',
            style: AppTheme.bodySmall.copyWith(
              color: AppTheme.mediumGray,
              fontSize: 11.sp,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _memberIdController.dispose();
    _messageController.dispose();
    super.dispose();
  }
}

