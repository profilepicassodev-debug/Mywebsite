import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../../../core/providers/audit_trail_provider.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
class AuditTrailPage extends StatefulWidget {
  const AuditTrailPage({super.key});

  @override
  State<AuditTrailPage> createState() => _AuditTrailPageState();
}

class _AuditTrailPageState extends State<AuditTrailPage> {
  final AuditTrailProvider _provider = AuditTrailProvider();
  String? _entity;
  String? _action;

  @override
  Widget build(BuildContext context) {
    final List<AuditEvent> data = _provider.filter(entity: _entity, action: _action);
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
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
                        color: NeonTheme.neonPurple.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        Icons.history_rounded,
                        color: NeonTheme.neonPurple,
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
                            'AUDIT TRAIL',
                            style: NeonTheme.headlineSmall.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w900,
                              height: 1.2,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Track system activities',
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
            // Filter Section
            SliverToBoxAdapter(
              child: Container(
                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        decoration: BoxDecoration(
                          color: NeonTheme.bgCard,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: NeonTheme.bgCardLight),
                        ),
                        child: DropdownButton<String>(
                          value: _entity,
                          hint: Text('All Entities', style: TextStyle(color: NeonTheme.textSecondary, fontSize: 14.sp)),
                          isExpanded: true,
                          underline: const SizedBox(),
                          dropdownColor: NeonTheme.bgCard,
                          style: NeonTheme.bodyMedium,
                          items: <DropdownMenuItem<String>>[
                            const DropdownMenuItem<String>(value: null, child: Text('All')),
                            const DropdownMenuItem<String>(value: 'Member', child: Text('Member')),
                            const DropdownMenuItem<String>(value: 'Payment', child: Text('Payment')),
                            const DropdownMenuItem<String>(value: 'Training Plan', child: Text('Training Plan')),
                          ],
                          onChanged: (String? v) => setState(() => _entity = v),
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        decoration: BoxDecoration(
                          color: NeonTheme.bgCard,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: NeonTheme.bgCardLight),
                        ),
                        child: DropdownButton<String>(
                          value: _action,
                          hint: Text('All Actions', style: TextStyle(color: NeonTheme.textSecondary, fontSize: 14.sp)),
                          isExpanded: true,
                          underline: const SizedBox(),
                          dropdownColor: NeonTheme.bgCard,
                          style: NeonTheme.bodyMedium,
                          items: <DropdownMenuItem<String>>[
                            const DropdownMenuItem<String>(value: null, child: Text('All')),
                            const DropdownMenuItem<String>(value: 'Create', child: Text('Create')),
                            const DropdownMenuItem<String>(value: 'Update', child: Text('Update')),
                            const DropdownMenuItem<String>(value: 'Delete', child: Text('Delete')),
                          ],
                          onChanged: (String? v) => setState(() => _action = v),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Audit Events List
            data.isEmpty
                ? SliverFillRemaining(
                    child: Center(
                      child: Container(
                        padding: EdgeInsets.all(40.w),
                        child: PremiumCard(
                          padding: EdgeInsets.all(40.w),
                          borderRadius: 20.0,
                          accentColor: NeonTheme.neonPurple,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.history_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                              SizedBox(height: 20.h),
                              Text(
                                'No audit events found',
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
                        final AuditEvent e = data[index];
                        Color actionColor;
                        switch (e.action.toLowerCase()) {
                          case 'create':
                            actionColor = NeonTheme.neonGreen;
                            break;
                          case 'update':
                            actionColor = NeonTheme.neonYellow;
                            break;
                          case 'delete':
                            actionColor = NeonTheme.neonRed;
                            break;
                          default:
                            actionColor = NeonTheme.neonBlue;
                        }
                        
                        return Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                          child: Container(
                            padding: EdgeInsets.all(16.w),
                            decoration: BoxDecoration(
                              color: NeonTheme.bgCard,
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(color: actionColor.withOpacity(0.2), width: 1),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40.w,
                                  height: 40.w,
                                  decoration: BoxDecoration(
                                    color: actionColor.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(10.r),
                                  ),
                                  child: Icon(
                                    e.action == 'Create' ? Icons.add_rounded : e.action == 'Update' ? Icons.edit_rounded : Icons.delete_rounded,
                                    color: actionColor,
                                    size: 20.sp,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            e.entity,
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                          SizedBox(width: 8.w),
                                          Container(
                                            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                                            decoration: BoxDecoration(
                                              color: actionColor.withOpacity(0.2),
                                              borderRadius: BorderRadius.circular(100.r),
                                              border: Border.all(color: actionColor.withOpacity(0.4), width: 1),
                                            ),
                                            child: Text(
                                              e.action.toUpperCase(),
                                              style: TextStyle(
                                                fontSize: 10.sp,
                                                fontWeight: FontWeight.w800,
                                                color: actionColor,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 4.h),
                                      Text(
                                        e.userName,
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w500,
                                          color: NeonTheme.textSecondary,
                                        ),
                                      ),
                                      SizedBox(height: 4.h),
                                      Text(
                                        DateFormat('MMM dd, yyyy HH:mm').format(e.timestamp.toLocal()),
                                        style: TextStyle(
                                          fontSize: 11.sp,
                                          fontWeight: FontWeight.w500,
                                          color: NeonTheme.textTertiary,
                                        ),
                                      ),
                                      if (e.details.isNotEmpty) ...[
                                        SizedBox(height: 6.h),
                                        Text(
                                          e.details,
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w500,
                                            color: NeonTheme.textSecondary,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      childCount: data.length,
                    ),
                  ),
                  ],
                ),
      ),
    );
  }
}


