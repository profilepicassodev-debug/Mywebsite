import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:thexl_gym_app/core/error/exceptions.dart';
import 'package:thexl_gym_app/core/error/failures.dart';
import 'package:thexl_gym_app/core/network/network_info.dart';
import 'package:thexl_gym_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:thexl_gym_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:thexl_gym_app/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, AuthResponseModel>> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final response = await remoteDataSource.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        await localDataSource.cacheAuthData(response);
        await localDataSource.cacheUserData(response.user);
        return Right(response);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } on CacheException catch (e) {
        return Left(CacheFailure(message: e.message));
      }
    } else {
      return Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, AuthResponseModel>> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
    Map<String, dynamic>? additionalData,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final response = await remoteDataSource.signUpWithEmailAndPassword(
          email: email,
          password: password,
          name: name,
          additionalData: additionalData,
        );
        await localDataSource.cacheAuthData(response);
        await localDataSource.cacheUserData(response.user);
        return Right(response);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } on CacheException catch (e) {
        return Left(CacheFailure(message: e.message));
      }
    } else {
      return Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, void>> sendPasswordResetEmail(String email) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.sendPasswordResetEmail(email);
        return const Right(null);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, AuthResponseModel>> confirmPasswordReset({
    required String code,
    required String newPassword,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final response = await remoteDataSource.confirmPasswordReset(
          code: code,
          newPassword: newPassword,
        );
        await localDataSource.cacheAuthData(response);
        await localDataSource.cacheUserData(response.user);
        return Right(response);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } on CacheException catch (e) {
        return Left(CacheFailure(message: e.message));
      }
    } else {
      return Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, AuthResponseModel>> refreshToken(String refreshToken) async {
    if (await networkInfo.isConnected) {
      try {
        final response = await remoteDataSource.refreshToken(refreshToken);
        await localDataSource.cacheAuthData(response);
        return Right(response);
      } on ServerException catch (e) {
        await localDataSource.clearAuthData();
        await localDataSource.clearUserData();
        return Left(SessionExpiredFailure(message: e.message));
      } on CacheException catch (e) {
        return Left(CacheFailure(message: e.message));
      }
    } else {
      return Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      if (await networkInfo.isConnected) {
        await remoteDataSource.signOut();
      }
      await localDataSource.clearAuthData();
      await localDataSource.clearUserData();
      await localDataSource.clearBiometricCredentials();
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, bool>> isSignedIn() async {
    try {
      final authData = await localDataSource.getCachedAuthData();
      return Right(authData != null);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, AuthUserModel?>> getCurrentUser() async {
    try {
      final user = await localDataSource.getCachedUserData();
      return Right(user);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> sendEmailVerification() async {
    // Implementation for email verification
    return const Right(null);
  }

  @override
  Future<Either<Failure, bool>> isEmailVerified() async {
    // Implementation for checking email verification status
    return const Right(true);
  }

  @override
  Future<Either<Failure, bool>> isBiometricAvailable() async {
    // Implementation for checking biometric availability
    return const Right(false);
  }

  @override
  Future<Either<Failure, AuthResponseModel>> authenticateWithBiometrics() async {
    // Implementation for biometric authentication
    return Left(FeatureNotAvailableFailure());
  }

  @override
  Future<Either<Failure, void>> enableBiometricAuth({
    required String email,
    required String password,
  }) async {
    try {
      await localDataSource.cacheBiometricCredentials(
        email: email,
        password: password,
      );
      await localDataSource.setBiometricAuthEnabled(true);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> updateProfile({
    required String userId,
    String? name,
    String? phoneNumber,
    String? photoUrl,
    Map<String, dynamic>? metadata,
  }) async {
    // Implementation for updating user profile
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    // Implementation for changing password
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> enableTwoFactorAuth() async {
    // Implementation for enabling 2FA
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> disableTwoFactorAuth() async {
    // Implementation for disabling 2FA
    return const Right(null);
  }

  @override
  Future<Either<Failure, bool>> isTwoFactorEnabled() async {
    // Implementation for checking 2FA status
    return const Right(false);
  }

  @override
  Future<Either<Failure, AuthResponseModel>> signInWithGoogle() async {
    // Implementation for Google Sign-In
    return Left(FeatureNotAvailableFailure());
  }

  @override
  Future<Either<Failure, AuthResponseModel>> signInWithApple() async {
    // Implementation for Apple Sign-In
    return Left(FeatureNotAvailableFailure());
  }

  @override
  Future<Either<Failure, AuthResponseModel>> signInWithFacebook() async {
    // Implementation for Facebook Sign-In
    return Left(FeatureNotAvailableFailure());
  }
}
