import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:local_auth/local_auth.dart';
import 'package:thexl_gym/core/theme/app_theme.dart';
import 'package:thexl_gym/core/widgets/custom_button.dart';

class BiometricSetupPage extends StatefulWidget {
  final bool isFirstTime;

  const BiometricSetupPage({
    Key? key,
    this.isFirstTime = false,
  }) : super(key: key);

  @override
  _BiometricSetupPageState createState() => _BiometricSetupPageState();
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
          SnackBar(content: Text('Error: ${e.message}')),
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
          SnackBar(content: Text('Authentication failed: ${e.message}')),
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
    return Scaffold(
      appBar: widget.isFirstTime
          ? null
          : AppBar(
              title: const Text('Biometric Login'),
              elevation: 0,
            ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.isFirstTime) SizedBox(height: 40.h),
              Icon(
                _getBiometricIcon(),
                size: 100.w,
                color: Theme.of(context).primaryColor,
              ),
              SizedBox(height: 32.h),
              Text(
                'Enable ${_biometricType} Login',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16.h),
              Text(
                'Use your ${_biometricType.toLowerCase()} to log in faster and more securely.',
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 40.h),
              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else if (!_biometricAvailable)
                _buildUnavailableBiometrics()
              else
                _buildBiometricOptions(),
              if (!widget.isFirstTime) ...[
                SizedBox(height: 24.h),
                TextButton(
                  onPressed: _skipBiometricSetup,
                  child: const Text('Not Now'),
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
        CustomButton(
          onPressed: _enableBiometric,
          child: Text('Enable $_biometricType'),
        ),
        SizedBox(height: 16.h),
        TextButton(
          onPressed: _skipBiometricSetup,
          child: Text(
            'Skip for Now',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).primaryColor,
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildUnavailableBiometrics() {
    return Column(
      children: [
        const Icon(Icons.error_outline, size: 48, color: Colors.orange),
        SizedBox(height: 16.h),
        Text(
          'Biometric authentication is not available on this device.',
          style: Theme.of(context).textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 16.h),
        CustomButton(
          onPressed: _skipBiometricSetup,
          child: const Text('Continue'),
        ),
      ],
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
