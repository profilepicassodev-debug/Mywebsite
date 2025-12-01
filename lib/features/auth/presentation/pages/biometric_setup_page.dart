import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:local_auth/local_auth.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';

class BiometricSetupPage extends StatefulWidget {
  final bool isFirstTime;

  const BiometricSetupPage({
    super.key,
    this.isFirstTime = false,
  });

  @override
  State<BiometricSetupPage> createState() => _BiometricSetupPageState();
}

class _BiometricSetupPageState extends State<BiometricSetupPage> {
  final LocalAuthentication _localAuth = LocalAuthentication();
  bool _isLoading = false;
  bool _biometricAvailable = false;
  List<BiometricType> _availableBiometrics = [];
  String _biometricType = '';

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  Future<void> _checkBiometrics() async {
    setState(() => _isLoading = true);
    
    try {
      bool canCheckBiometrics = await _localAuth.canCheckBiometrics;
      List<BiometricType> availableBiometrics = [];
      
      if (canCheckBiometrics) {
        availableBiometrics = await _localAuth.getAvailableBiometrics();
      }
      
      if (mounted) {
        setState(() {
          _biometricAvailable = canCheckBiometrics && availableBiometrics.isNotEmpty;
          _availableBiometrics = availableBiometrics;
          _biometricType = _getBiometricTypeName(availableBiometrics);
        });
      }
    } on PlatformException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.message}'),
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

  String _getBiometricTypeName(List<BiometricType> biometrics) {
    if (biometrics.contains(BiometricType.face)) {
      return 'Face ID';
    } else if (biometrics.contains(BiometricType.fingerprint)) {
      return 'Fingerprint';
    } else if (biometrics.contains(BiometricType.iris)) {
      return 'Iris Scan';
    } else if (biometrics.contains(BiometricType.strong) || 
               biometrics.contains(BiometricType.weak)) {
      return 'Biometric';
    }
    return 'Biometric';
  }

  Future<void> _enableBiometric() async {
    if (!_biometricAvailable) return;
    
    setState(() => _isLoading = true);
    
    try {
      bool authenticated = await _localAuth.authenticate(
        localizedReason: 'Enable ${_biometricType} for faster login',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
      
      if (authenticated && mounted) {
        // TODO: Save biometric preference to secure storage
        await Future.delayed(const Duration(milliseconds: 500));
        
        if (mounted) {
          if (widget.isFirstTime) {
            Navigator.pushReplacementNamed(context, '/dashboard');
          } else {
            Navigator.pop(context, true);
          }
        }
      }
    } on PlatformException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Authentication failed: ${e.message}'),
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

  void _skipBiometricSetup() {
    if (widget.isFirstTime) {
      Navigator.pushReplacementNamed(context, '/dashboard');
    } else {
      Navigator.pop(context, false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: widget.isFirstTime
          ? null
          : AppBar(
              title: Text(
                'Biometric Login',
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
              if (widget.isFirstTime) SizedBox(height: 40.h),
              GlassCard.strong(
                padding: EdgeInsets.all(40.w),
                child: Column(
                  children: [
                    Icon(
                      _getBiometricIcon(),
                      size: 100.sp,
                      color: AppTheme.primaryBlue,
                    ),
                    SizedBox(height: 32.h),
                    Text(
                      'Enable $_biometricType Login',
                      style: AppTheme.headlineSmall.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 24.sp,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      'Use your ${_biometricType.toLowerCase()} to log in faster and more securely.',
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
              if (_isLoading)
                Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
                  ),
                )
              else if (!_biometricAvailable)
                _buildUnavailableBiometrics()
              else
                _buildBiometricOptions(),
              if (!widget.isFirstTime) ...[
                SizedBox(height: 24.h),
                TextButton(
                  onPressed: _skipBiometricSetup,
                  child: Text(
                    'Not Now',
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

  Widget _buildBiometricOptions() {
    return Column(
      children: [
        GlassButton.primary(
          label: 'Enable $_biometricType',
          onPressed: _enableBiometric,
        ),
        SizedBox(height: 16.h),
        TextButton(
          onPressed: _skipBiometricSetup,
          child: Text(
            'Skip for Now',
            style: AppTheme.bodyMedium.copyWith(
              color: AppTheme.primaryBlue,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUnavailableBiometrics() {
    return GlassCard.strong(
      padding: EdgeInsets.all(24.w),
      child: Column(
        children: [
          Icon(Icons.error_outline, size: 48.sp, color: AppTheme.warning),
          SizedBox(height: 16.h),
          Text(
            'Biometric authentication is not available on this device.',
            style: AppTheme.bodyMedium.copyWith(
              color: AppTheme.darkGray,
              fontSize: 14.sp,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16.h),
          GlassButton.primary(
            label: 'Continue',
            onPressed: _skipBiometricSetup,
          ),
        ],
      ),
    );
  }

  IconData _getBiometricIcon() {
    if (_availableBiometrics.contains(BiometricType.face)) {
      return Icons.face_unlock_outlined;
    } else if (_availableBiometrics.contains(BiometricType.fingerprint)) {
      return Icons.fingerprint;
    } else if (_availableBiometrics.contains(BiometricType.iris)) {
      return Icons.remove_red_eye_outlined;
    }
    return Icons.security_outlined;
  }
}
