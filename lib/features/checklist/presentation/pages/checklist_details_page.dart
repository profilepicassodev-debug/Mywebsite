import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/checklist_provider.dart';
import '../../../../core/models/checklist_model.dart';

class ChecklistDetailsPage extends StatefulWidget {
  final PremiumChecklistModel? checklist;

  const ChecklistDetailsPage({super.key, this.checklist});

  @override
  State<ChecklistDetailsPage> createState() => _ChecklistDetailsPageState();
}

class _ChecklistDetailsPageState extends State<ChecklistDetailsPage> {
  late PremiumChecklistModel checklist;

  @override
  void initState() {
    super.initState();
    checklist = widget.checklist ?? PremiumChecklistModel(
      id: '',
      memberName: 'Sample Member',
      membershipId: 'MEM001',
      items: [],
      status: 'pending',
      isCompleted: false,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      completedAt: null,
      daysSinceStart: 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final completedItems = checklist.items.where((item) => item.isCompleted).length;
    final totalItems = checklist.items.length;
    final progress = totalItems > 0 ? completedItems / totalItems : 0.0;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Checklist Details',
          style: GoogleFonts.poppins(
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
            color: AppTheme.pureWhite,
          ),
        ),
        centerTitle: true, // Added for consistency
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: AppTheme.pureWhite,
        actions: [
          PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'complete',
                child: Row(
                  children: [
                    Icon(FontAwesomeIcons.circleCheck, size: 16.sp),
                    SizedBox(width: 8.w),
                    Text('Mark All Complete'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'reset',
                child: Row(
                  children: [
                    Icon(FontAwesomeIcons.arrowRotateLeft, size: 16.sp),
                    SizedBox(width: 8.w),
                    Text('Reset Checklist'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(FontAwesomeIcons.trash, size: 16.sp, color: AppTheme.errorColor),
                    SizedBox(width: 8.w),
                    Text('Delete Checklist', style: TextStyle(color: AppTheme.errorColor)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 80.h), // Added bottom padding
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  gradient: checklist.isCompleted 
                      ? AppTheme.successGradient
                      : AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: (checklist.isCompleted ? AppTheme.successColor : AppTheme.primaryColor).withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 60.w,
                          height: 60.w,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(30.r),
                          ),
                          child: Icon(
                            checklist.isCompleted 
                                ? FontAwesomeIcons.circleCheck
                                : FontAwesomeIcons.listCheck,
                            color: Colors.white,
                            size: 30.sp,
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
                                  fontSize: 24.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                'ID: ${checklist.membershipId ?? 'N/A'}',
                                style: GoogleFonts.poppins(
                                  fontSize: 16.sp,
                                  color: Colors.white.withValues(alpha: 0.9),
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
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Text(
                            checklist.isCompleted ? 'COMPLETED' : 'PENDING',
                            style: GoogleFonts.poppins(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      'Premium Membership Checklist',
                      style: GoogleFonts.poppins(
                        fontSize: 14.sp,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 30.h),

              // Progress Section
              Text(
                'Progress',
                style: GoogleFonts.poppins(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              SizedBox(height: 16.h),

              Container(
                padding: EdgeInsets.all(20.w),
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
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Completion Progress',
                          style: GoogleFonts.poppins(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          '$completedItems/$totalItems',
                          style: GoogleFonts.poppins(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        checklist.isCompleted ? AppTheme.successColor : AppTheme.primaryColor,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      '${(progress * 100).toInt()}% Complete',
                      style: GoogleFonts.poppins(
                        fontSize: 14.sp,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 30.h),

              // Checklist Items
              Text(
                'Checklist Items',
                style: GoogleFonts.poppins(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              SizedBox(height: 16.h),

              ...checklist.items.map((item) {
                return Container(
                  margin: EdgeInsets.only(bottom: 12.h),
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
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => _toggleItemCompletion(item),
                        child: Container(
                          width: 24.w,
                          height: 24.w,
                          decoration: BoxDecoration(
                            color: item.isCompleted 
                                ? AppTheme.successColor
                                : Colors.transparent,
                            border: Border.all(
                              color: item.isCompleted 
                                  ? AppTheme.successColor
                                  : Colors.grey[400]!,
                              width: 2.w,
                            ),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: item.isCompleted
                              ? Icon(
                                  FontAwesomeIcons.check,
                                  color: Colors.white,
                                  size: 12.sp,
                                )
                              : null,
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: GoogleFonts.poppins(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: item.isCompleted 
                                    ? AppTheme.textSecondary
                                    : AppTheme.textPrimary,
                                decoration: item.isCompleted 
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              item.description,
                              style: GoogleFonts.poppins(
                                fontSize: 14.sp,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                            if (item.isCompleted && item.completedAt != null) ...[
                              SizedBox(height: 4.h),
                              Text(
                                'Completed on ${_formatDate(item.completedAt!)}',
                                style: GoogleFonts.poppins(
                                  fontSize: 12.sp,
                                  color: AppTheme.successColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                            if (item.isCompleted && item.completedBy != null) ...[
                              Text(
                                'Completed by: ${item.completedBy}',
                                style: GoogleFonts.poppins(
                                  fontSize: 12.sp,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                            if (item.notes != null && item.notes!.isNotEmpty) ...[
                              SizedBox(height: 4.h),
                              Text(
                                'Notes: ${item.notes}',
                                style: GoogleFonts.poppins(
                                  fontSize: 12.sp,
                                  color: AppTheme.textSecondary,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (!item.isCompleted)
                        IconButton(
                          onPressed: () => _showCompleteItemDialog(item),
                          icon: Icon(
                            FontAwesomeIcons.check,
                            color: AppTheme.successColor,
                            size: 16.sp,
                          ),
                        ),
                    ],
                  ),
                );
              }).toList(),

              SizedBox(height: 30.h),

              // Member Information
              Text(
                'Member Information',
                style: GoogleFonts.poppins(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              SizedBox(height: 16.h),

              Container(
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
                    _buildInfoRow('Member Name', checklist.memberName ?? 'Unknown'),
                    _buildInfoRow('Membership ID', checklist.membershipId ?? 'N/A'),
                    _buildInfoRow('Created Date', checklist.createdAt != null ? _formatDate(checklist.createdAt!) : 'N/A'),
                    _buildInfoRow('Days Since Start', '${checklist.daysSinceStart} days'),
                    if (checklist.completedAt != null)
                      _buildInfoRow('Completed Date', _formatDate(checklist.completedAt!)),
                  ],
                ),
              ),

              SizedBox(height: 30.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: AppTheme.textPrimary,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _toggleItemCompletion(ChecklistItemModel item) {
    final checklistProvider = Provider.of<ChecklistProvider>(context, listen: false);
    
    checklistProvider.updateChecklistItem(
      checklist.id,
      item.id,
      !item.isCompleted,
      'Admin', // In a real app, this would be the current user
      item.notes,
    );
    
    // Update local checklist
    final itemIndex = checklist.items.indexWhere((i) => i.id == item.id);
    if (itemIndex != -1) {
      setState(() {
        checklist.items[itemIndex] = item.copyWith(
          isCompleted: !item.isCompleted,
          completedAt: !item.isCompleted ? DateTime.now() : null,
          completedBy: !item.isCompleted ? 'Admin' : null,
        );
        
        // Update overall completion status
        final allCompleted = checklist.items.every((i) => i.isCompleted);
        checklist = checklist.copyWith(
          isCompleted: allCompleted,
          completedAt: allCompleted ? DateTime.now() : null,
        );
      });
    }
  }

  void _showCompleteItemDialog(ChecklistItemModel item) {
    final notesController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Complete Item'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Mark "${item.name}" as completed?'),
            SizedBox(height: 16.h),
            TextField(
              controller: notesController,
              decoration: InputDecoration(
                labelText: 'Notes (Optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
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
              Navigator.pop(context);
              _toggleItemCompletion(item);
              if (notesController.text.isNotEmpty) {
                // Update notes
                final checklistProvider = Provider.of<ChecklistProvider>(context, listen: false);
                checklistProvider.updateChecklistItem(
                  checklist.id,
                  item.id,
                  true,
                  'Admin',
                  notesController.text,
                );
              }
            },
            child: Text('Complete'),
          ),
        ],
      ),
    );
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'complete':
        _markAllComplete();
        break;
      case 'reset':
        _resetChecklist();
        break;
      case 'delete':
        _deleteChecklist();
        break;
    }
  }

  void _markAllComplete() {
    final checklistProvider = Provider.of<ChecklistProvider>(context, listen: false);
    
    for (final item in checklist.items) {
      if (!item.isCompleted) {
        checklistProvider.updateChecklistItem(
          checklist.id,
          item.id,
          true,
          'Admin',
          item.notes,
        );
      }
    }
    
    setState(() {
      checklist = checklist.copyWith(
        isCompleted: true,
        completedAt: DateTime.now(),
      );
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('All items marked as complete'),
        backgroundColor: AppTheme.successColor,
      ),
    );
  }

  void _resetChecklist() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Reset Checklist'),
        content: Text('Are you sure you want to reset this checklist? All completed items will be marked as pending.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              final checklistProvider = Provider.of<ChecklistProvider>(context, listen: false);
              
              for (final item in checklist.items) {
                checklistProvider.updateChecklistItem(
                  checklist.id,
                  item.id,
                  false,
                  null,
                  null,
                );
              }
              
              setState(() {
                checklist = checklist.copyWith(
                  isCompleted: false,
                  completedAt: null,
                );
              });
              
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Checklist reset successfully'),
                  backgroundColor: AppTheme.warningColor,
                ),
              );
            },
            child: Text('Reset'),
          ),
        ],
      ),
    );
  }

  void _deleteChecklist() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Checklist'),
        content: Text('Are you sure you want to delete this checklist? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Provider.of<ChecklistProvider>(context, listen: false)
                  .deleteChecklist(checklist.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Checklist deleted successfully'),
                  backgroundColor: AppTheme.errorColor,
                ),
              );
            },
            child: Text('Delete', style: TextStyle(color: AppTheme.errorColor)),
          ),
        ],
      ),
    );
  }
}
