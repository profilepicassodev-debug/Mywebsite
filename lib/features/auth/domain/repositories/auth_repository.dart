import 'package:dartz/dartz.dart';
import 'package:thexl_gym/core/error/failures.dart';
import 'package:thexl_gym/features/auth/data/models/auth_response_model.dart';
import 'package:thexl_gym/features/auth/data/models/auth_user_model.dart';

abstract class AuthRepository {
  // Email & Password Authentication
  Future<Either<Failure, AuthResponseModel>> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  Future<Either<Failure, AuthResponseModel>> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
    Map<String, dynamic>? additionalData,
  });

  Future<Either<Failure, void>> sendPasswordResetEmail(String email);
  
  Future<Either<Failure, AuthResponseModel>> confirmPasswordReset({
    required String code,
    required String newPassword,
  });

  // Social Authentication
  Future<Either<Failure, AuthResponseModel>> signInWithGoogle();
  Future<Either<Failure, AuthResponseModel>> signInWithApple();
  Future<Either<Failure, AuthResponseModel>> signInWithFacebook();

  // Token Management
  Future<Either<Failure, AuthResponseModel>> refreshToken(String refreshToken);
  Future<Either<Failure, void>> signOut();
  
  // Session Management
  Future<Either<Failure, bool>> isSignedIn();
  Future<Either<Failure, AuthUserModel?>> getCurrentUser();
  
  // Email Verification
  Future<Either<Failure, void>> sendEmailVerification();
  Future<Either<Failure, bool>> isEmailVerified();
  
  // Biometric Authentication
  Future<Either<Failure, bool>> isBiometricAvailable();
  Future<Either<Failure, AuthResponseModel>> authenticateWithBiometrics();
  Future<Either<Failure, void>> enableBiometricAuth({
    required String email,
    required String password,
  });
  
  // Account Management
  Future<Either<Failure, void>> updateProfile({
    required String userId,
    String? name,
    String? phoneNumber,
    String? photoUrl,
    Map<String, dynamic>? metadata,
  });
  
  Future<Either<Failure, void>> changePassword({
    required String currentPassword,
    required String newPassword,
  });
  
  // Multi-factor Authentication
  Future<Either<Failure, void>> enableTwoFactorAuth();
  Future<Either<Failure, void>> disableTwoFactorAuth();
  Future<Either<Failure, bool>> isTwoFactorEnabled();
}
