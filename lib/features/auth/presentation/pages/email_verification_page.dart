import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';

class EmailVerificationPage extends StatefulWidget {
  final String email;
  final bool isSignUpFlow;

  const EmailVerificationPage({
    super.key,
    required this.email,
    this.isSignUpFlow = false,
  });

  @override
  State<EmailVerificationPage> createState() => _EmailVerificationPageState();
}

class _EmailVerificationPageState extends State<EmailVerificationPage> {
  bool _isLoading = false;
  bool _isResending = false;
  bool _isVerified = false;
  int _resendTimeout = 30;
  Timer? _resendTimer;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
    // TODO: Start email verification status polling
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    _resendTimeout = 30;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendTimeout > 0) {
        setState(() => _resendTimeout--);
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> _resendVerificationEmail() async {
    if (_resendTimeout > 0) return;
    
    setState(() => _isResending = true);
    
    try {
      // TODO: Implement resend verification email
      await Future.delayed(const Duration(seconds: 1)); // Simulate API call
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Verification email sent'),
            backgroundColor: AppTheme.success,
          ),
        );
        _startResendTimer();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isResending = false);
      }
    }
  }

  Future<void> _checkVerificationStatus() async {
    if (_isVerified) return;
    
    setState(() => _isLoading = true);
    
    try {
      // TODO: Implement email verification status check
      await Future.delayed(const Duration(seconds: 2)); // Simulate API call
      
      if (mounted) {
        setState(() => _isVerified = true);
        _navigateAfterVerification();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error checking verification status: ${e.toString()}'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _navigateAfterVerification() {
    if (widget.isSignUpFlow) {
      // Navigate to complete profile or dashboard
      Navigator.pushReplacementNamed(context, '/complete-profile');
    } else {
      // Navigate to login with success message
      Navigator.popUntil(context, (route) => route.isFirst);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Email verified successfully'),
          backgroundColor: AppTheme.success,
        ),
      );
    }
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Verify Email',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.pureBlack),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: 40.h),
              GlassCard.strong(
                padding: EdgeInsets.all(40.w),
                child: Column(
                  children: [
                    Icon(
                      Icons.mark_email_read_outlined,
                      size: 80.sp,
                      color: AppTheme.primaryBlue,
                    ),
                    SizedBox(height: 24.h),
                    Text(
                      'Verify Your Email',
                      style: AppTheme.headlineSmall.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 24.sp,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      'We\'ve sent a verification link to',
                      style: AppTheme.bodyMedium.copyWith(
                        color: AppTheme.darkGray,
                        fontSize: 14.sp,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      widget.email,
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryBlue,
                        fontSize: 16.sp,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 24.h),
                    Text(
                      'Please check your email and click the verification link to continue.',
                      style: AppTheme.bodyMedium.copyWith(
                        color: AppTheme.darkGray,
                        fontSize: 14.sp,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 40.h),
              GlassButton.primary(
                label: _isLoading ? 'Checking...' : 'I\'ve Verified My Email',
                onPressed: _isLoading ? null : _checkVerificationStatus,
                isLoading: _isLoading,
              ),
              SizedBox(height: 16.h),
              TextButton(
                onPressed: _resendTimeout > 0 || _isResending
                    ? null
                    : _resendVerificationEmail,
                child: _isResending
                    ? CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
                      )
                    : Text(
                        _resendTimeout > 0
                            ? 'Resend in $_resendTimeout seconds'
                            : 'Resend Verification Email',
                        style: AppTheme.bodyMedium.copyWith(
                          color: _resendTimeout > 0 || _isResending
                              ? AppTheme.mediumGray
                              : AppTheme.primaryBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
              if (widget.isSignUpFlow) ...[  
                SizedBox(height: 16.h),
                TextButton(
                  onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                  child: Text(
                    'Already have an account? Sign In',
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.primaryBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
