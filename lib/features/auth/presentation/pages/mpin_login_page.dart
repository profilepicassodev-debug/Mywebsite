import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/auth_provider.dart';

class MPINLoginPage extends StatefulWidget {
  const MPINLoginPage({Key? key}) : super(key: key);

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
        const SnackBar(
          content: Text('Biometric authentication not available'),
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
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Enter MPIN'),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pushReplacementNamed('/login');
            },
            child: const Text('Use Password'),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 40),
                    Icon(
                      Icons.lock_outline,
                      size: 80,
                      color: Theme.of(context).primaryColor,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Enter Your MPIN',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Enter your 4-6 digit PIN to continue',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 40),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(6, (index) {
                        return Container(
                          width: 50,
                          height: 50,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          child: TextField(
                            controller: _controllers[index],
                            focusNode: _focusNodes[index],
                            textAlign: TextAlign.center,
                            keyboardType: TextInputType.number,
                            maxLength: 1,
                            obscureText: true,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                            decoration: InputDecoration(
                              counterText: '',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: index < _enteredMPIN.length,
                              fillColor: Theme.of(context).primaryColor.withOpacity(0.1),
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
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red[300]!),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.error_outline, color: Colors.red[700]),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _errorMessage,
                                style: TextStyle(color: Colors.red[700]),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 40),
                    Consumer<AuthProvider>(
                      builder: (context, authProvider, _) {
                        if (authProvider.isBiometricAvailable &&
                            authProvider.isBiometricEnabled) {
                          return Column(
                            children: [
                              IconButton(
                                onPressed: _isLoading ? null : _tryBiometric,
                                icon: const Icon(Icons.fingerprint),
                                iconSize: 64,
                                color: Theme.of(context).primaryColor,
                              ),
                              const SizedBox(height: 8),
                              const Text('Use Biometric'),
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
              const Padding(
                padding: EdgeInsets.all(24.0),
                child: CircularProgressIndicator(),
              ),
          ],
        ),
      ),
    );
  }
}

