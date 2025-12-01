import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';

class MPINLoginPage extends StatefulWidget {
  const MPINLoginPage({super.key});

  @override
  State<MPINLoginPage> createState() => _MPINLoginPageState();
}

class _MPINLoginPageState extends State<MPINLoginPage> {
  String _enteredMPIN = '';
  String _errorMessage = '';
  bool _isLoading = false;
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());

  @override
  void dispose() {
    for (var node in _focusNodes) {
      node.dispose();
    }
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _onDigitEntered(String digit, int index) {
    if (index < 6) {
      setState(() {
        _enteredMPIN += digit;
        _errorMessage = '';
      });

      if (index < 5) {
        _focusNodes[index + 1].requestFocus();
      } else {
        // All digits entered, verify MPIN
        _verifyMPIN();
      }
    }
  }

  void _onBackspace(int index) {
    if (index > 0 && _enteredMPIN.isNotEmpty) {
      setState(() {
        _enteredMPIN = _enteredMPIN.substring(0, _enteredMPIN.length - 1);
        _controllers[index].clear();
        _errorMessage = '';
      });
      _focusNodes[index - 1].requestFocus();
    } else if (index == 0) {
      setState(() {
        _enteredMPIN = '';
        _controllers[0].clear();
        _errorMessage = '';
      });
    }
  }

  Future<void> _verifyMPIN() async {
    if (_enteredMPIN.length < 4) {
      setState(() {
        _errorMessage = 'MPIN must be at least 4 digits';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.loginWithMPIN(_enteredMPIN);

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (success) {
      Navigator.of(context).pushReplacementNamed('/dashboard');
    } else {
      setState(() {
        _errorMessage = authProvider.errorMessage ?? 'Invalid MPIN';
        _enteredMPIN = '';
        for (var controller in _controllers) {
          controller.clear();
        }
        _focusNodes[0].requestFocus();
      });
    }
  }

  Future<void> _tryBiometric() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (!authProvider.isBiometricAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Biometric authentication not available'),
          backgroundColor: AppTheme.warning,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final success = await authProvider.loginWithBiometric();

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (success) {
      Navigator.of(context).pushReplacementNamed('/dashboard');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage ?? 'Biometric authentication failed'),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Enter MPIN',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pushReplacementNamed('/login');
            },
            child: Text(
              'Use Password',
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.primaryBlue,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.pureBlack),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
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
                            Icons.lock_outline,
                            size: 80.sp,
                            color: AppTheme.primaryBlue,
                          ),
                          SizedBox(height: 24.h),
                          Text(
                            'Enter Your MPIN',
                            style: AppTheme.headlineSmall.copyWith(
                              fontWeight: FontWeight.w800,
                              fontSize: 24.sp,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            'Enter your 4-6 digit PIN to continue',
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(6, (index) {
                        return Container(
                          width: 50.w,
                          height: 50.w,
                          margin: EdgeInsets.symmetric(horizontal: 4.w),
                          child: TextField(
                            controller: _controllers[index],
                            focusNode: _focusNodes[index],
                            textAlign: TextAlign.center,
                            keyboardType: TextInputType.number,
                            maxLength: 1,
                            obscureText: true,
                            style: AppTheme.titleLarge.copyWith(
                              fontSize: 24.sp,
                              fontWeight: FontWeight.bold,
                            ),
                            decoration: InputDecoration(
                              counterText: '',
                              filled: index < _enteredMPIN.length,
                              fillColor: AppTheme.primaryBlue.withValues(alpha: 0.1),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                                borderSide: BorderSide(
                                  color: AppTheme.pureWhite.withValues(alpha: 0.3),
                                  width: 1.5,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                                borderSide: BorderSide(
                                  color: AppTheme.pureWhite.withValues(alpha: 0.3),
                                  width: 1.5,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                                borderSide: BorderSide(
                                  color: AppTheme.primaryBlue,
                                  width: 2,
                                ),
                              ),
                              contentPadding: EdgeInsets.zero,
                            ),
                            onChanged: (value) {
                              if (value.isNotEmpty) {
                                _onDigitEntered(value, index);
                              }
                            },
                            onTap: () {
                              if (index < _enteredMPIN.length) {
                                // Clear from this position onwards
                                setState(() {
                                  _enteredMPIN = _enteredMPIN.substring(0, index);
                                  for (int i = index; i < 6; i++) {
                                    _controllers[i].clear();
                                  }
                                });
                              }
                            },
                          ),
                        );
                      }),
                    ),
                    if (_errorMessage.isNotEmpty) ...[
                      SizedBox(height: 24.h),
                      GlassCard(
                        padding: EdgeInsets.all(12.w),
                        child: Row(
                          children: [
                            Icon(Icons.error_outline, color: AppTheme.error, size: 20.sp),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: Text(
                                _errorMessage,
                                style: AppTheme.bodySmall.copyWith(
                                  color: AppTheme.error,
                                  fontSize: 12.sp,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    SizedBox(height: 40.h),
                    Consumer<AuthProvider>(
                      builder: (context, authProvider, _) {
                        if (authProvider.isBiometricAvailable &&
                            authProvider.isBiometricEnabled) {
                          return Column(
                            children: [
                              IconButton(
                                onPressed: _isLoading ? null : _tryBiometric,
                                icon: Icon(
                                  Icons.fingerprint,
                                  size: 64.sp,
                                  color: AppTheme.primaryBlue,
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                'Use Biometric',
                                style: AppTheme.bodyMedium.copyWith(
                                  color: AppTheme.darkGray,
                                ),
                              ),
                            ],
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ],
                ),
              ),
            ),
            if (_isLoading)
              Padding(
                padding: EdgeInsets.all(24.w),
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
