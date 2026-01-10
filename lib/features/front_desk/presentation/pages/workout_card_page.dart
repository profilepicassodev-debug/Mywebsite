import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import 'package:intl/intl.dart';

class WorkoutCardPage extends StatefulWidget {
  const WorkoutCardPage({super.key});

  @override
  State<WorkoutCardPage> createState() => _WorkoutCardPageState();
}

class _WorkoutCardPageState extends State<WorkoutCardPage> {
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _workoutCards = [];
  final _formKey = GlobalKey<FormState>();
  final _memberIdController = TextEditingController();
  final _trainerNameController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _createdDate;

  @override
  void initState() {
    super.initState();
    _fetchWorkoutCards();
  }

  @override
  void dispose() {
    _memberIdController.dispose();
    _trainerNameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _fetchWorkoutCards() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching workout cards...');
      final response = await api.ApiService().get('/front-desk/workout-cards');
      final data = api.ApiService().handleResponse(response);
      print('✅ Workout cards response: ${data.runtimeType}');
      
      List<Map<String, dynamic>> cardsList = [];
      if (data is List) {
        cardsList = (data as List).map<Map<String, dynamic>>((e) => e as Map<String, dynamic>).toList();
      } else if (data is Map) {
        final dataMap = data as Map<String, dynamic>;
        final listData = dataMap['data'];
        if (listData is List) {
          cardsList = (listData as List).map<Map<String, dynamic>>((e) => e as Map<String, dynamic>).toList();
        }
      }
      
      print('✅ Parsed ${cardsList.length} workout cards');
      setState(() {
        _workoutCards = cardsList;
      });
    } catch (e) {
      print('❌ Error fetching workout cards: $e');
      Get.snackbar('Error', 'Failed to fetch workout cards: ${e.toString()}');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _createWorkoutCard() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      await api.ApiService().post(
        '/front-desk/workout-cards',
        body: {
          'member_id': _memberIdController.text,
          'trainer_name': _trainerNameController.text,
          'notes': _notesController.text,
          'created_date': _createdDate?.toIso8601String().split('T')[0] ?? DateFormat('yyyy-MM-dd').format(DateTime.now()),
        },
      );
      Get.snackbar('Success', 'Workout card created!', backgroundColor: NeonTheme.neonGreen, colorText: Colors.white);
      setState(() {
        _showForm = false;
        _memberIdController.clear();
        _trainerNameController.clear();
        _notesController.clear();
        _createdDate = null;
      });
      _fetchWorkoutCards();
    } catch (e) {
      Get.snackbar('Error', 'Failed to create workout card: ${e.toString()}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => setState(() => _showForm = !_showForm),
        backgroundColor: NeonTheme.neonGreen,
        icon: Icon(_showForm ? Icons.close_rounded : Icons.add_rounded, color: Colors.black),
        label: Text(
          _showForm ? 'Close Form' : 'New Workout Card',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonOrange))
            : RefreshIndicator(
                onRefresh: _fetchWorkoutCards,
                color: NeonTheme.neonOrange,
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
                                color: NeonTheme.neonOrange.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.sports_gymnastics_rounded,
                                color: NeonTheme.neonOrange,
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
                                    'WORKOUT CARDS',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage workout cards',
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
                            accentColor: NeonTheme.neonOrange,
                            enableGlow: true,
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Create Workout Card', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                              SizedBox(height: 20.h),
                              _buildFormField(
                                controller: _memberIdController,
                                label: 'Member ID',
                                icon: Icons.person_rounded,
                                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                              ),
                              SizedBox(height: 16.h),
                              _buildFormField(
                                controller: _trainerNameController,
                                label: 'Trainer Name',
                                icon: Icons.fitness_center_rounded,
                                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                              ),
                              SizedBox(height: 16.h),
                              GestureDetector(
                                onTap: () async {
                                  final date = await showDatePicker(
                                    context: context,
                                    initialDate: DateTime.now(),
                                    firstDate: DateTime.now(),
                                    lastDate: DateTime.now().add(const Duration(days: 365)),
                                    builder: (context, child) {
                                      return Theme(
                                        data: Theme.of(context).copyWith(
                                          colorScheme: ColorScheme.dark(
                                            primary: NeonTheme.neonOrange,
                                            surface: NeonTheme.bgCard,
                                          ),
                                        ),
                                        child: child!,
                                      );
                                    },
                                  );
                                  if (date != null) {
                                    setState(() => _createdDate = date);
                                  }
                                },
                                child: Container(
                                  padding: EdgeInsets.all(16.w),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.95),
                                    borderRadius: BorderRadius.circular(16.r),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.calendar_today_rounded, color: NeonTheme.textSecondary),
                                      SizedBox(width: 12.w),
                                      Text(
                                        _createdDate != null
                                            ? DateFormat('MMM dd, yyyy').format(_createdDate!)
                                            : 'Select Created Date',
                                        style: TextStyle(
                                          color: _createdDate != null ? NeonTheme.textPrimary : NeonTheme.textSecondary,
                                          fontSize: 15.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 16.h),
                              _buildFormField(
                                controller: _notesController,
                                label: 'Notes',
                                icon: Icons.note_rounded,
                                maxLines: 3,
                              ),
                              SizedBox(height: 20.h),
                              ElevatedButton(
                                onPressed: _createWorkoutCard,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: NeonTheme.neonOrange,
                                  foregroundColor: Colors.white,
                                  padding: EdgeInsets.symmetric(vertical: 14.h),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                                  minimumSize: Size(double.infinity, 0),
                                ),
                                child: Text('Create Card', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        ),
                      ),
                        ),
                      ),
                    // Workout Cards List
                    _workoutCards.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: Container(
                                padding: EdgeInsets.all(40.w),
                                child: PremiumCard(
                                  padding: EdgeInsets.all(40.w),
                                  borderRadius: 20.0,
                                  accentColor: NeonTheme.neonOrange,
                                  child: Column(
                                    children: [
                                      Icon(Icons.fitness_center_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        'No workout cards found',
                                        style: TextStyle(
                                          fontSize: 18.sp,
                                          fontWeight: FontWeight.w700,
                                          color: NeonTheme.textSecondary,
                                        ),
                                      ),
                                      SizedBox(height: 8.h),
                                      Text(
                                        'Pull down to refresh',
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          color: NeonTheme.textTertiary,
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
                                  child: _buildCardWidget(_workoutCards[index]),
                                );
                              },
                              childCount: _workoutCards.length,
                            ),
                          ),
                    // Bottom padding for FAB
                    SliverToBoxAdapter(child: SizedBox(height: 80.h)),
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

  Widget _buildCardWidget(Map<String, dynamic> card) {
    final memberName = card['member_name'] ?? card['member']?['name'] ?? 'Unknown';
    final trainerName = card['trainer_name'] ?? 'N/A';
    final createdDate = _formatDate(card['created_date'] ?? card['created_at']);
    final notes = card['notes'] ?? '';

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: NeonTheme.neonOrange.withOpacity(0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: NeonTheme.neonOrange.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(Icons.fitness_center_rounded, color: NeonTheme.neonOrange, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(memberName, style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                    SizedBox(height: 4.h),
                    Text('Trainer: $trainerName', style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Icon(Icons.calendar_today_rounded, size: 14.sp, color: NeonTheme.textSecondary),
              SizedBox(width: 4.w),
              Text(createdDate, style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary)),
            ],
          ),
          if (notes.toString().isNotEmpty) ...[
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: NeonTheme.bgCardLight,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.note_outlined, size: 16.sp, color: NeonTheme.textSecondary),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(notes, style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'N/A';
    try {
      final dateTime = DateTime.parse(date.toString());
      return DateFormat('MMM dd, yyyy').format(dateTime);
    } catch (e) {
      return date.toString();
    }
  }
}
