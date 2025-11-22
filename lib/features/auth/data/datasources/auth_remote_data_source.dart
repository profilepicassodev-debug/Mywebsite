import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:thexl_gym_app/core/constants/app_constants.dart';
import 'package:thexl_gym_app/core/error/exceptions.dart';
import 'package:thexl_gym_app/features/auth/data/models/auth_response_model.dart';
import 'package:thexl_gym_app/features/auth/data/models/auth_user_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthResponseModel> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  Future<AuthResponseModel> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
    Map<String, dynamic>? additionalData,
  });

  Future<void> sendPasswordResetEmail(String email);
  Future<AuthResponseModel> confirmPasswordReset({
    required String code,
    required String newPassword,
  });
  Future<AuthResponseModel> refreshToken(String refreshToken);
  Future<AuthUserModel> getCurrentUser();
  Future<void> signOut();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final http.Client client;
  final String baseUrl;

  AuthRemoteDataSourceImpl({
    required this.client,
    this.baseUrl = AppConstants.apiUrl,
  });

  @override
  Future<AuthResponseModel> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final response = await client.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      return AuthResponseModel.fromJson(jsonDecode(response.body));
    } else {
      throw ServerException(
        message: _parseErrorMessage(response),
        statusCode: response.statusCode,
      );
    }
  }

  @override
  Future<AuthResponseModel> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
    Map<String, dynamic>? additionalData,
  }) async {
    final body = {
      'email': email,
      'password': password,
      'name': name,
      ...?additionalData,
    };

    final response = await client.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (response.statusCode == 201) {
      return AuthResponseModel.fromJson(jsonDecode(response.body));
    } else {
      throw ServerException(
        message: _parseErrorMessage(response),
        statusCode: response.statusCode,
      );
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    final response = await client.post(
      Uri.parse('$baseUrl/auth/forgot-password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email}),
    );

    if (response.statusCode != 200) {
      throw ServerException(
        message: _parseErrorMessage(response),
        statusCode: response.statusCode,
      );
    }
  }

  @override
  Future<AuthResponseModel> confirmPasswordReset({
    required String code,
    required String newPassword,
  }) async {
    final response = await client.post(
      Uri.parse('$baseUrl/auth/reset-password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'token': code,
        'password': newPassword,
      }),
    );

    if (response.statusCode == 200) {
      return AuthResponseModel.fromJson(jsonDecode(response.body));
    } else {
      throw ServerException(
        message: _parseErrorMessage(response),
        statusCode: response.statusCode,
      );
    }
  }

  @override
  Future<AuthResponseModel> refreshToken(String refreshToken) async {
    final response = await client.post(
      Uri.parse('$baseUrl/auth/refresh-token'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $refreshToken',
      },
    );

    if (response.statusCode == 200) {
      return AuthResponseModel.fromJson(jsonDecode(response.body));
    } else {
      throw ServerException(
        message: _parseErrorMessage(response),
        statusCode: response.statusCode,
      );
    }
  }

  @override
  Future<AuthUserModel> getCurrentUser() async {
    final response = await client.get(
      Uri.parse('$baseUrl/auth/me'),
      headers: await _getAuthHeaders(),
    );

    if (response.statusCode == 200) {
      return AuthUserModel.fromJson(jsonDecode(response.body));
    } else {
      throw ServerException(
        message: _parseErrorMessage(response),
        statusCode: response.statusCode,
      );
    }
  }

  @override
  Future<void> signOut() async {
    final response = await client.post(
      Uri.parse('$baseUrl/auth/logout'),
      headers: await _getAuthHeaders(),
    );

    if (response.statusCode != 200) {
      throw ServerException(
        message: _parseErrorMessage(response),
        statusCode: response.statusCode,
      );
    }
  }

  // Helper methods
  Future<Map<String, String>> _getAuthHeaders() async {
    // TODO: Get access token from secure storage
    final token = ''; // Get from secure storage
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  String _parseErrorMessage(http.Response response) {
    try {
      final error = jsonDecode(response.body);
      return error['message'] ?? 'An error occurred';
    } catch (_) {
      return 'An error occurred';
    }
  }
}
