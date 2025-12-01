import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';

class MPINSetupPage extends StatefulWidget {
  final bool isFirstTime;

  const MPINSetupPage({super.key, this.isFirstTime = true});

  @override
  State<MPINSetupPage> createState() => _MPINSetupPageState();
}

class _MPINSetupPageState extends State<MPINSetupPage> {
  final TextEditingController _mpinController = TextEditingController();
  final TextEditingController _confirmMpinController = TextEditingController();
  final FocusNode _mpinFocus = FocusNode();
  final FocusNode _confirmMpinFocus = FocusNode();
  bool _obscureMpin = true;
  bool _obscureConfirmMpin = true;
  String _errorMessage = '';
  bool _isLoading = false;

  @override
  void dispose() {
    _mpinController.dispose();
    _confirmMpinController.dispose();
    _mpinFocus.dispose();
    _confirmMpinFocus.dispose();
    super.dispose();
  }

  bool _validateMPIN() {
    if (_mpinController.text.length < 4 || _mpinController.text.length > 6) {
      setState(() {
        _errorMessage = 'MPIN must be 4-6 digits';
      });
      return false;
    }

    if (!RegExp(r'^\d+$').hasMatch(_mpinController.text)) {
      setState(() {
        _errorMessage = 'MPIN must contain only numbers';
      });
      return false;
    }

    if (_mpinController.text != _confirmMpinController.text) {
      setState(() {
        _errorMessage = 'MPINs do not match';
      });
      return false;
    }

    setState(() {
      _errorMessage = '';
    });
    return true;
  }

  Future<void> _setupMPIN() async {
    if (!_validateMPIN()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.setupMPIN(_mpinController.text);

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (success) {
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('MPIN setup successful!'),
          backgroundColor: AppTheme.success,
        ),
      );
    } else {
      setState(() {
        _errorMessage = authProvider.errorMessage ?? 'Failed to setup MPIN';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Setup MPIN',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        centerTitle: true,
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
                      Icons.lock_outline,
                      size: 80.sp,
                      color: AppTheme.primaryBlue,
                    ),
                    SizedBox(height: 24.h),
                    Text(
                      widget.isFirstTime
                          ? 'Create Your MPIN'
                          : 'Change Your MPIN',
                      style: AppTheme.headlineSmall.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 24.sp,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      widget.isFirstTime
                          ? 'Set up a 4-6 digit PIN for quick login'
                          : 'Enter your new 4-6 digit PIN',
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
              GlassTextField(
                controller: _mpinController,
                hintText: 'Enter MPIN',
                prefixIcon: Icons.lock,
                obscureText: _obscureMpin,
                keyboardType: TextInputType.number,
                maxLength: 6,
                textAlign: TextAlign.center,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureMpin ? Icons.visibility : Icons.visibility_off,
                    color: AppTheme.mediumGray,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscureMpin = !_obscureMpin;
                    });
                  },
                ),
                onChanged: (_) {
                  if (_errorMessage.isNotEmpty) {
                    setState(() {
                      _errorMessage = '';
                    });
                  }
                },
                onSubmitted: (_) {
                  _confirmMpinFocus.requestFocus();
                },
              ),
              SizedBox(height: 16.h),
              GlassTextField(
                controller: _confirmMpinController,
                hintText: 'Confirm MPIN',
                prefixIcon: Icons.lock_outline,
                obscureText: _obscureConfirmMpin,
                keyboardType: TextInputType.number,
                maxLength: 6,
                textAlign: TextAlign.center,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureConfirmMpin ? Icons.visibility : Icons.visibility_off,
                    color: AppTheme.mediumGray,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscureConfirmMpin = !_obscureConfirmMpin;
                    });
                  },
                ),
                onChanged: (_) {
                  if (_errorMessage.isNotEmpty) {
                    setState(() {
                      _errorMessage = '';
                    });
                  }
                },
                onSubmitted: (_) {
                  _setupMPIN();
                },
              ),
              if (_errorMessage.isNotEmpty) ...[
                SizedBox(height: 16.h),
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
              SizedBox(height: 32.h),
              GlassButton.primary(
                label: 'Setup MPIN',
                onPressed: _isLoading ? null : _setupMPIN,
                isLoading: _isLoading,
              ),
              if (widget.isFirstTime) ...[
                SizedBox(height: 16.h),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(false);
                  },
                  child: Text(
                    'Skip for now',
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
