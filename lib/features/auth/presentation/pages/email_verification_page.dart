import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thexl_gym/core/theme/app_theme.dart';
import 'package:thexl_gym/core/widgets/custom_button.dart';

class EmailVerificationPage extends StatefulWidget {
  final String email;
  final bool isSignUpFlow;

  const EmailVerificationPage({
    Key? key,
    required this.email,
    this.isSignUpFlow = false,
  }) : super(key: key);

  @override
  _EmailVerificationPageState createState() => _EmailVerificationPageState();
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
          const SnackBar(content: Text('Verification email sent')),
        );
        _startResendTimer();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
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
          SnackBar(content: Text('Error checking verification status: ${e.toString()}')),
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
        const SnackBar(content: Text('Email verified successfully')),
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify Email'),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: 40.h),
              Icon(
                Icons.mark_email_read_outlined,
                size: 80.w,
                color: Theme.of(context).primaryColor,
              ),
              SizedBox(height: 24.h),
              Text(
                'Verify Your Email',
                style: Theme.of(context).textTheme.headline4,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16.h),
              Text(
                'We\'ve sent a verification link to',
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8.h),
              Text(
                widget.email,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 24.h),
              Text(
                'Please check your email and click the verification link to continue.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 40.h),
              CustomButton(
                onPressed: _isLoading ? null : _checkVerificationStatus,
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text('I\'ve Verified My Email'),
              ),
              SizedBox(height: 16.h),
              TextButton(
                onPressed: _resendTimeout > 0 || _isResending
                    ? null
                    : _resendVerificationEmail,
                child: _isResending
                    ? const CircularProgressIndicator()
                    : Text(
                        _resendTimeout > 0
                            ? 'Resend in $_resendTimeout seconds'
                            : 'Resend Verification Email',
                      ),
              ),
              if (widget.isSignUpFlow) ...[  
                SizedBox(height: 16.h),
                TextButton(
                  onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                  child: const Text('Already have an account? Sign In'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
