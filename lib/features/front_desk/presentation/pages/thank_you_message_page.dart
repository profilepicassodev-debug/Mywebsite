import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class ThankYouMessagePage extends StatefulWidget {
  const ThankYouMessagePage({super.key});

  @override
  State<ThankYouMessagePage> createState() => _ThankYouMessagePageState();
}

class _ThankYouMessagePageState extends State<ThankYouMessagePage> {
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

  @override
  void dispose() {
    _memberIdController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _fetchMessages() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching thank you messages...');
      final response = await api.ApiService().get('/front-desk/thank-you-messages');
      final data = api.ApiService().handleResponse(response);
      print('✅ Thank you messages response: ${data.runtimeType}');
      
      List<Map<String, dynamic>> messagesList = [];
      if (data is List) {
        messagesList = (data as List).map<Map<String, dynamic>>((e) => e as Map<String, dynamic>).toList();
      } else if (data is Map) {
        final dataMap = data as Map<String, dynamic>;
        final listData = dataMap['data'];
        if (listData is List) {
          messagesList = (listData as List).map<Map<String, dynamic>>((e) => e as Map<String, dynamic>).toList();
        }
      }
      
      print('✅ Parsed ${messagesList.length} messages');
      setState(() {
        _messages = messagesList;
      });
    } catch (e) {
      print('❌ Error fetching messages: $e');
      Get.snackbar('Error', 'Failed to fetch messages: ${e.toString()}');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _sendMessage() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      await api.ApiService().post(
        '/front-desk/thank-you-messages',
        body: {
          'member_id': _memberIdController.text,
          'message': _messageController.text,
          'message_type': _messageType,
        },
      );
      Get.snackbar('Success', 'Thank you message sent!', backgroundColor: NeonTheme.neonGreen, colorText: Colors.white);
      setState(() {
        _showForm = false;
        _memberIdController.clear();
        _messageController.clear();
      });
      _fetchMessages();
    } catch (e) {
      Get.snackbar('Error', 'Failed to send message: ${e.toString()}');
    }
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'birthday':
        return NeonTheme.neonPink;
      case 'anniversary':
        return NeonTheme.neonPurple;
      case 'festival':
        return NeonTheme.neonOrange;
      default:
        return NeonTheme.neonBlue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => setState(() => _showForm = !_showForm),
        backgroundColor: NeonTheme.neonPink,
        icon: Icon(_showForm ? Icons.close_rounded : Icons.add_rounded, color: Colors.black),
        label: Text(
          _showForm ? 'Close Form' : 'Send Message',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonPink))
            : RefreshIndicator(
                onRefresh: _fetchMessages,
                color: NeonTheme.neonPink,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    // Aesthetic Header - Full Width (Member Design System Style)
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(12.w),
                              decoration: BoxDecoration(
                                color: NeonTheme.neonPink.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.message_rounded,
                                color: NeonTheme.neonPink,
                                size: 28.sp,
                              ),
                            ),
                            SizedBox(width: 16.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'THANK YOU MESSAGES',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Send appreciation messages',
                                    style: NeonTheme.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Create Form
                    if (_showForm)
                      SliverToBoxAdapter(
                        child: Container(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                          child: PremiumCard(
                            padding: EdgeInsets.all(20.w),
                            borderRadius: 20.0,
                            accentColor: NeonTheme.neonPink,
                            enableGlow: true,
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Send Thank You Message', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                              SizedBox(height: 20.h),
                              _buildFormField(
                                controller: _memberIdController,
                                label: 'Member ID',
                                icon: Icons.person_rounded,
                                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                              ),
                              SizedBox(height: 16.h),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 12.w),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.95),
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                                child: DropdownButtonFormField<String>(
                                  value: _messageType,
                                  decoration: InputDecoration(
                                    labelText: 'Message Type',
                                    labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                    border: InputBorder.none,
                                  ),
                                  dropdownColor: Colors.white,
                                  style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                                  items: const [
                                    DropdownMenuItem(value: 'visit', child: Text('Visit')),
                                    DropdownMenuItem(value: 'birthday', child: Text('Birthday')),
                                    DropdownMenuItem(value: 'anniversary', child: Text('Anniversary')),
                                    DropdownMenuItem(value: 'festival', child: Text('Festival')),
                                  ],
                                  onChanged: (String? v) => setState(() => _messageType = v ?? 'visit'),
                                ),
                              ),
                              SizedBox(height: 16.h),
                              _buildFormField(
                                controller: _messageController,
                                label: 'Message',
                                icon: Icons.message_rounded,
                                maxLines: 5,
                                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                              ),
                              SizedBox(height: 20.h),
                              ElevatedButton(
                                onPressed: _sendMessage,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: NeonTheme.neonPink,
                                  foregroundColor: Colors.white,
                                  padding: EdgeInsets.symmetric(vertical: 14.h),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                                  minimumSize: Size(double.infinity, 0),
                                ),
                                child: Text('Send Message', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        ),
                      ),
                        ),
                      ),
                    // Messages List
                    _messages.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: Container(
                                padding: EdgeInsets.all(40.w),
                                child: PremiumCard(
                                  padding: EdgeInsets.all(40.w),
                                  borderRadius: 20.0,
                                  accentColor: NeonTheme.neonPink,
                                  child: Column(
                                    children: [
                                      Icon(Icons.message_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        'No messages found',
                                        style: TextStyle(
                                          fontSize: 18.sp,
                                          fontWeight: FontWeight.w700,
                                          color: NeonTheme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                return Padding(
                                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                  child: _buildMessageCard(_messages[index]),
                                );
                              },
                              childCount: _messages.length,
                            ),
                          ),
                    // Bottom padding for FAB
                    SliverToBoxAdapter(child: SizedBox(height: 80.h)                          ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: validator,
        style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: NeonTheme.textSecondary),
          prefixIcon: Icon(icon, color: NeonTheme.textSecondary),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16.r),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white.withOpacity(0.95),
        ),
      ),
    );
  }

  Widget _buildMessageCard(Map<String, dynamic> msg) {
    final memberName = msg['member_name'] ?? msg['member']?['name'] ?? 'Unknown';
    final message = msg['message'] ?? '';
    final type = (msg['message_type'] ?? msg['type'] ?? 'visit').toString();
    final sent = msg['sent'] ?? false;
    final typeColor = _getTypeColor(type);

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: typeColor.withOpacity(0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: typeColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(Icons.message_rounded, color: typeColor, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(memberName, style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                    SizedBox(height: 4.h),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: typeColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        type.toUpperCase(),
                        style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: typeColor),
                      ),
                    ),
                  ],
                ),
              ),
              if (sent)
                Container(
                  padding: EdgeInsets.all(6.w),
                  decoration: BoxDecoration(
                    color: NeonTheme.neonGreen.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.check_circle_rounded, size: 20.sp, color: NeonTheme.neonGreen),
                ),
            ],
          ),
          if (message.toString().isNotEmpty) ...[
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: NeonTheme.bgCardLight,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(message, style: TextStyle(fontSize: 14.sp, color: Colors.white)),
            ),
          ],
        ],
      ),
    );
  }
}
