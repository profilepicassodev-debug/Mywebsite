import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import 'package:intl/intl.dart';

class CardPlansPage extends StatefulWidget {
  const CardPlansPage({super.key});

  @override
  State<CardPlansPage> createState() => _CardPlansPageState();
}

class _CardPlansPageState extends State<CardPlansPage> {
  bool _loading = true;
  List<Map<String, dynamic>> _workoutCards = [];

  @override
  void initState() {
    super.initState();
    _fetchWorkoutCards();
  }

  Future<void> _fetchWorkoutCards() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching workout cards...');
      final response = await api.floorSupervisorApi.getWorkoutCards();
      print('✅ Workout cards response: ${response.runtimeType}');
      
      List<Map<String, dynamic>> cardsList = [];
      if (response is List) {
        cardsList = List<Map<String, dynamic>>.from(response);
      } else {
        try {
          final mapResponse = response as Map;
          final data = mapResponse['data'];
          if (data != null && data is List) {
            cardsList = List<Map<String, dynamic>>.from((data as List).map((e) => e as Map<String, dynamic>));
          }
        } catch (e) {
          cardsList = [];
        }
      }
      
      print('✅ Parsed ${cardsList.length} workout cards');
      setState(() {
        _workoutCards = cardsList;
        _loading = false;
      });
    } catch (e) {
      print('❌ Error fetching workout cards: $e');
      Get.snackbar('Error', 'Failed to fetch workout cards: ${e.toString()}');
      setState(() => _loading = false);
    }
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'N/A';
    try {
      return DateFormat('MMM dd, yyyy').format(DateTime.parse(date.toString()));
    } catch (e) {
      return date.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      appBar: AppBar(
        backgroundColor: NeonTheme.bgPrimary,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.white, size: 24.sp),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Card Plans',
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonYellow))
            : RefreshIndicator(
                onRefresh: _fetchWorkoutCards,
                color: NeonTheme.neonYellow,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    // Header
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(12.w),
                              decoration: BoxDecoration(
                                color: NeonTheme.neonYellow.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.sports_gymnastics_rounded,
                                color: NeonTheme.neonYellow,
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
                                    'View workout card plans',
                                    style: NeonTheme.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.refresh_rounded, color: NeonTheme.neonYellow),
                              onPressed: _fetchWorkoutCards,
                              tooltip: 'Refresh',
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Stats Card
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: PremiumStatCard(
                          title: 'Total Cards',
                          value: '${_workoutCards.length}',
                          icon: Icons.sports_gymnastics_rounded,
                          accentColor: NeonTheme.neonYellow,
                        ),
                      ),
                    ),
                    // Workout Cards List
                    _workoutCards.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: Padding(
                                padding: EdgeInsets.all(40.w),
                                child: PremiumCard(
                                  padding: EdgeInsets.all(40.w),
                                  borderRadius: 20.0,
                                  accentColor: NeonTheme.neonYellow,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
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
                                final card = _workoutCards[index];
                                return Padding(
                                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                  child: _buildCardWidget(card),
                                );
                              },
                              childCount: _workoutCards.length,
                            ),
                          ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildCardWidget(Map<String, dynamic> card) {
    final memberName = card['member_name'] ?? card['member']?['name'] ?? 'Unknown';
    final trainerName = card['trainer_name'] ?? 'N/A';
    final createdDate = _formatDate(card['created_date'] ?? card['created_at']);
    final notes = card['notes'] ?? '';

    return PremiumCard(
      padding: EdgeInsets.all(20.w),
      borderRadius: 20.0,
      accentColor: NeonTheme.neonYellow,
      enableGlow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: NeonTheme.neonYellow.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(Icons.fitness_center_rounded, color: NeonTheme.neonYellow, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      memberName,
                      style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Trainer: $trainerName',
                      style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(color: NeonTheme.bgCardLight),
          SizedBox(height: 12.h),
          Row(
            children: [
              Icon(Icons.calendar_today_rounded, size: 16.sp, color: NeonTheme.neonBlue),
              SizedBox(width: 8.w),
              Text(
                'Created: $createdDate',
                style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
              ),
            ],
          ),
          if (notes.isNotEmpty) ...[
            SizedBox(height: 12.h),
            Text(
              'Notes:',
              style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 4.h),
            Text(
              notes,
              style: TextStyle(fontSize: 14.sp, color: Colors.white),
            ),
          ],
        ],
      ),
    );
  }
}
