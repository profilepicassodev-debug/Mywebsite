import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/error/exceptions.dart';
import '../models/employee_document_model.dart';

class EmployeeRepositoryImpl {
  final ApiClient apiClient;

  EmployeeRepositoryImpl({required this.apiClient});

  /// Get employee profile
  Future<Map<String, dynamic>> getEmployeeProfile(String employeeId) async {
    try {
      final response = await apiClient.get('/employees/$employeeId/profile');

      if (response.data['ok'] == true) {
        return response.data;
      } else {
        throw ServerException('Failed to fetch employee profile');
      }
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error');
    }
  }

  /// Get attendance summary
  Future<AttendanceSummaryModel> getAttendanceSummary(
    String employeeId, {
    int? month,
    int? year,
  }) async {
    try {
      final response = await apiClient.get(
        '/employees/$employeeId/attendance-summary',
        queryParameters: {
          if (month != null) 'month': month,
          if (year != null) 'year': year,
        },
      );

      if (response.data['ok'] == true) {
        return AttendanceSummaryModel.fromJson(response.data);
      } else {
        throw ServerException('Failed to fetch attendance summary');
      }
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error');
    }
  }

  /// Get employee documents
  Future<List<EmployeeDocumentModel>> getDocuments(
    String employeeId, {
    String? documentType,
  }) async {
    try {
      final response = await apiClient.get(
        '/employees/$employeeId/documents',
        queryParameters: documentType != null ? {'document_type': documentType} : null,
      );

      if (response.data['ok'] == true) {
        final documents = (response.data['documents'] as List)
            .map((json) => EmployeeDocumentModel.fromJson(json))
            .toList();
        return documents;
      } else {
        throw ServerException('Failed to fetch documents');
      }
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error');
    }
  }

  /// Upload employee document
  Future<EmployeeDocumentModel> uploadDocument({
    required String employeeId,
    required String documentType,
    required String documentName,
    required String filePath,
    String? notes,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath),
        'document_type': documentType,
        'document_name': documentName,
        if (notes != null) 'notes': notes,
      });

      final response = await apiClient.post(
        '/employees/$employeeId/documents',
        data: formData,
      );

      if (response.data['ok'] == true) {
        return EmployeeDocumentModel.fromJson(response.data['document']);
      } else {
        throw ServerException('Failed to upload document');
      }
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error');
    }
  }

  /// Delete employee document
  Future<void> deleteDocument(String documentId) async {
    try {
      final response = await apiClient.delete('/employees/documents/$documentId');

      if (response.data['ok'] != true) {
        throw ServerException('Failed to delete document');
      }
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error');
    }
  }

  /// Get employee appreciation
  Future<List<EmployeeAppreciationModel>> getAppreciation(String employeeId) async {
    try {
      final response = await apiClient.get('/employees/$employeeId/appreciation');

      if (response.data['ok'] == true) {
        final appreciation = (response.data['appreciation'] as List)
            .map((json) => EmployeeAppreciationModel.fromJson(json))
            .toList();
        return appreciation;
      } else {
        throw ServerException('Failed to fetch appreciation');
      }
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error');
    }
  }

  /// Get employee remarks
  Future<List<EmployeeRemarkModel>> getRemarks(
    String employeeId, {
    bool includePrivate = false,
  }) async {
    try {
      final response = await apiClient.get(
        '/employees/$employeeId/remarks',
        queryParameters: {'include_private': includePrivate},
      );

      if (response.data['ok'] == true) {
        final remarks = (response.data['remarks'] as List)
            .map((json) => EmployeeRemarkModel.fromJson(json))
            .toList();
        return remarks;
      } else {
        throw ServerException('Failed to fetch remarks');
      }
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error');
    }
  }

  /// Upload employee photo
  Future<String> uploadPhoto({
    required String employeeId,
    required String filePath,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath),
      });

      final response = await apiClient.post(
        '/employees/$employeeId/photo',
        data: formData,
      );

      if (response.data['ok'] == true) {
        return response.data['photo_url'];
      } else {
        throw ServerException('Failed to upload photo');
      }
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error');
    }
  }

  /// Get salary structure
  Future<Map<String, dynamic>> getSalaryStructure(String employeeId) async {
    try {
      final response = await apiClient.get('/employees/$employeeId/salary-structure');

      if (response.data['ok'] == true) {
        return response.data['salary_structure'] ?? {};
      } else {
        throw ServerException('Failed to fetch salary structure');
      }
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error');
    }
  }
}
