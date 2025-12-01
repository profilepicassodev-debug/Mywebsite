import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/providers/checklist_provider.dart';
import '../../../../core/models/checklist_model.dart';
import 'checklist_details_page.dart';

class PremiumChecklistPage extends StatefulWidget {
  const PremiumChecklistPage({super.key});

  @override
  State<PremiumChecklistPage> createState() => _PremiumChecklistPageState();
}

class _PremiumChecklistPageState extends State<PremiumChecklistPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ChecklistProvider>(context, listen: false).loadChecklists();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Premium Checklists',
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
            onPressed: () => _showFilterDialog(context),
            icon: Icon(Icons.filter_list_outlined, size: 24.sp),
          ),
          IconButton(
            onPressed: () => _showCreateChecklistDialog(context),
            icon: Icon(Icons.add_outlined, size: 24.sp),
          ),
        ],
      ),
      body: SafeArea(
        child: Consumer<ChecklistProvider>(
          builder: (context, checklistProvider, child) {
            if (checklistProvider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return Column(
              children: [
                // Stats Cards
                Padding(
                  padding: EdgeInsets.all(20.w),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Total',
                          checklistProvider.checklists.length.toString(),
                          FontAwesomeIcons.listCheck,
                          AppTheme.primaryColor,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: _buildStatCard(
                          'Pending',
                          checklistProvider.pendingChecklists.length.toString(),
                          FontAwesomeIcons.clock,
                          AppTheme.warningColor,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: _buildStatCard(
                          'Overdue',
                          checklistProvider.overdueChecklists.length.toString(),
                          FontAwesomeIcons.triangleExclamation,
                          AppTheme.errorColor,
                        ),
                      ),
                    ],
                  ),
                ),

                // Filter Chips
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip('All', checklistProvider.filter == 'all'),
                        SizedBox(width: 8.w),
                        _buildFilterChip('Pending', checklistProvider.filter == 'pending'),
                        SizedBox(width: 8.w),
                        _buildFilterChip('Completed', checklistProvider.filter == 'completed'),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 20.h),

                // Checklists List
                Expanded(
                  child: checklistProvider.filteredChecklists.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                FontAwesomeIcons.listCheck,
                                size: 64.sp,
                                color: Colors.grey[400],
                              ),
                              SizedBox(height: 16.h),
                              Text(
                                'No checklists found',
                                style: GoogleFonts.poppins(
                                  fontSize: 18.sp,
                                  color: Colors.grey[600],
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                'Create a checklist for a premium member',
                                style: GoogleFonts.poppins(
                                  fontSize: 14.sp,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 80.h),
                          itemCount: checklistProvider.filteredChecklists.length,
                          itemBuilder: (context, index) {
                            final checklist = checklistProvider.filteredChecklists[index];
                            return _buildChecklistCard(checklist);
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24.sp),
          SizedBox(height: 8.h),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 12.sp,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected) {
    return FilterChip(
      label: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 12.sp,
          color: isSelected ? Colors.white : AppTheme.textPrimary,
        ),
      ),
      selected: isSelected,
      onSelected: (selected) {
        Provider.of<ChecklistProvider>(context, listen: false)
            .setFilter(selected ? label.toLowerCase() : 'all');
      },
      backgroundColor: Colors.white,
      selectedColor: AppTheme.primaryColor,
      checkmarkColor: Colors.white,
      side: BorderSide(
        color: isSelected ? AppTheme.primaryColor : Colors.grey[300]!,
      ),
    );
  }

  Widget _buildChecklistCard(PremiumChecklistModel checklist) {
    final completedItems = checklist.items.where((item) => item.isCompleted).length;
    final totalItems = checklist.items.length;
    final progress = totalItems > 0 ? completedItems / totalItems : 0.0;
    
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => Get.to(() => ChecklistDetailsPage(checklist: checklist)),
        borderRadius: BorderRadius.circular(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 50.w,
                  height: 50.w,
                  decoration: BoxDecoration(
                    color: checklist.isCompleted 
                        ? AppTheme.successColor.withValues(alpha: 0.1)
                        : AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(25.r),
                  ),
                  child: Icon(
                    checklist.isCompleted 
                        ? FontAwesomeIcons.circleCheck
                        : FontAwesomeIcons.listCheck,
                    color: checklist.isCompleted 
                        ? AppTheme.successColor
                        : AppTheme.primaryColor,
                    size: 24.sp,
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        checklist.memberName ?? 'Unknown Member',
                        style: GoogleFonts.poppins(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'ID: ${checklist.membershipId}',
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: checklist.isCompleted 
                        ? AppTheme.successColor.withValues(alpha: 0.1)
                        : AppTheme.warningColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    checklist.isCompleted ? 'COMPLETED' : 'PENDING',
                    style: GoogleFonts.poppins(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: checklist.isCompleted 
                          ? AppTheme.successColor
                          : AppTheme.warningColor,
                    ),
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 16.h),
            
            // Progress Bar
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      checklist.isCompleted ? AppTheme.successColor : AppTheme.primaryColor,
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Text(
                  '$completedItems/$totalItems',
                  style: GoogleFonts.poppins(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 12.h),
            
            // Checklist Items Preview
            ...checklist.items.take(2).map((item) {
              return Padding(
                padding: EdgeInsets.only(bottom: 4.h),
                child: Row(
                  children: [
                    Icon(
                      item.isCompleted 
                          ? FontAwesomeIcons.circleCheck
                          : FontAwesomeIcons.circle,
                      size: 14.sp,
                      color: item.isCompleted 
                          ? AppTheme.successColor
                          : Colors.grey[400],
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        item.name,
                        style: GoogleFonts.poppins(
                          fontSize: 12.sp,
                          color: item.isCompleted 
                              ? AppTheme.textSecondary
                              : AppTheme.textPrimary,
                          decoration: item.isCompleted 
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
            
            if (checklist.items.length > 2) ...[
              SizedBox(height: 4.h),
              Text(
                '+${checklist.items.length - 2} more items',
                style: GoogleFonts.poppins(
                  fontSize: 12.sp,
                  color: AppTheme.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            
            SizedBox(height: 12.h),
            
            // Days Since Start
            Row(
              children: [
                Icon(
                  FontAwesomeIcons.calendar,
                  size: 12.sp,
                  color: AppTheme.textSecondary,
                ),
                SizedBox(width: 8.w),
                Text(
                  '${checklist.daysSinceStart} days since membership start',
                  style: GoogleFonts.poppins(
                    fontSize: 12.sp,
                    color: AppTheme.textSecondary,
                  ),
                ),
                if (checklist.daysSinceStart > 7 && !checklist.isCompleted) ...[
                  SizedBox(width: 8.w),
                  Icon(
                    FontAwesomeIcons.triangleExclamation,
                    size: 12.sp,
                    color: AppTheme.errorColor,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'Overdue',
                    style: GoogleFonts.poppins(
                      fontSize: 12.sp,
                      color: AppTheme.errorColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showFilterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Filter Checklists',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Filter options will be implemented here'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showCreateChecklistDialog(BuildContext context) {
    final nameController = TextEditingController();
    final membershipIdController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Create New Checklist',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Member Name',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16.h),
            TextField(
              controller: membershipIdController,
              decoration: InputDecoration(
                labelText: 'Membership ID',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (nameController.text.isNotEmpty && membershipIdController.text.isNotEmpty) {
                Provider.of<ChecklistProvider>(context, listen: false).createChecklist(
                  DateTime.now().millisecondsSinceEpoch.toString(),
                  nameController.text,
                  membershipIdController.text,
                );
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Checklist created successfully'),
                    backgroundColor: AppTheme.successColor,
                  ),
                );
              }
            },
            child: Text('Create'),
          ),
        ],
      ),
    );
  }
}
