import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/error/exceptions.dart';
import '../models/stock_model.dart';

class StockRepositoryImpl {
  final ApiClient apiClient;

  StockRepositoryImpl({required this.apiClient});

  /// Get stock categories
  Future<List<StockCategoryModel>> getCategories({String? locationId}) async {
    try {
      final response = await apiClient.get(
        '/stock/categories',
        queryParameters: locationId != null ? {'location_id': locationId} : null,
      );

      if (response.data['ok'] == true) {
        return (response.data['categories'] as List)
            .map((json) => StockCategoryModel.fromJson(json))
            .toList();
      }
      throw ServerException('Failed to fetch categories');
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error');
    }
  }

  /// Get all stock (consolidated)
  Future<Map<String, List<dynamic>>> getAllStock({
    String? locationId,
    bool lowStockOnly = false,
  }) async {
    try {
      final response = await apiClient.get(
        '/stock/all',
        queryParameters: {
          if (locationId != null) 'location_id': locationId,
          'low_stock_only': lowStockOnly,
        },
      );

      if (response.data['ok'] == true) {
        return Map<String, List<dynamic>>.from(response.data['stock_by_type']);
      }
      throw ServerException('Failed to fetch stock');
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error');
    }
  }

  /// Get low stock alerts
  Future<List<dynamic>> getLowStockAlerts({String? locationId}) async {
    try {
      final response = await apiClient.get(
        '/stock/low-stock-alert',
        queryParameters: locationId != null ? {'location_id': locationId} : null,
      );

      if (response.data['ok'] == true) {
        return response.data['low_stock_items'];
      }
      throw ServerException('Failed to fetch low stock alerts');
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error');
    }
  }

  /// Get nutricare stock
  Future<List<NutricareStockModel>> getNutricareStock({
    String? locationId,
    bool lowStockOnly = false,
  }) async {
    try {
      final response = await apiClient.get(
        '/stock/nutricare',
        queryParameters: {
          if (locationId != null) 'location_id': locationId,
          'low_stock_only': lowStockOnly,
        },
      );

      if (response.data['ok'] == true) {
        return (response.data['stock'] as List)
            .map((json) => NutricareStockModel.fromJson(json))
            .toList();
      }
      throw ServerException('Failed to fetch nutricare stock');
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error');
    }
  }

  /// Update nutricare stock quantity
  Future<NutricareStockModel> updateNutricareStock({
    required String stockId,
    required int quantityChange,
    String? notes,
  }) async {
    try {
      final response = await apiClient.patch(
        '/stock/nutricare/$stockId',
        data: {
          'quantity_change': quantityChange,
          if (notes != null) 'notes': notes,
        },
      );

      if (response.data['ok'] == true) {
        return NutricareStockModel.fromJson(response.data['stock']);
      }
      throw ServerException('Failed to update stock');
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error');
    }
  }

  /// Get housekeeping stock
  Future<List<HousekeepingStockModel>> getHousekeepingStock({
    String? locationId,
    bool lowStockOnly = false,
  }) async {
    try {
      final response = await apiClient.get(
        '/stock/housekeeping',
        queryParameters: {
          if (locationId != null) 'location_id': locationId,
          'low_stock_only': lowStockOnly,
        },
      );

      if (response.data['ok'] == true) {
        return (response.data['stock'] as List)
            .map((json) => HousekeepingStockModel.fromJson(json))
            .toList();
      }
      throw ServerException('Failed to fetch housekeeping stock');
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error');
    }
  }

  /// Update housekeeping stock quantity
  Future<HousekeepingStockModel> updateHousekeepingStock({
    required String stockId,
    required int quantityChange,
    String? notes,
  }) async {
    try {
      final response = await apiClient.patch(
        '/stock/housekeeping/$stockId',
        data: {
          'quantity_change': quantityChange,
          if (notes != null) 'notes': notes,
        },
      );

      if (response.data['ok'] == true) {
        return HousekeepingStockModel.fromJson(response.data['stock']);
      }
      throw ServerException('Failed to update stock');
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error');
    }
  }

  /// Get machine stock
  Future<List<MachineStockModel>> getMachineStock({
    String? locationId,
    String? condition,
    bool maintenanceDue = false,
  }) async {
    try {
      final response = await apiClient.get(
        '/stock/machines',
        queryParameters: {
          if (locationId != null) 'location_id': locationId,
          if (condition != null) 'condition': condition,
          'maintenance_due': maintenanceDue,
        },
      );

      if (response.data['ok'] == true) {
        return (response.data['machines'] as List)
            .map((json) => MachineStockModel.fromJson(json))
            .toList();
      }
      throw ServerException('Failed to fetch machine stock');
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error');
    }
  }

  /// Get maintenance log
  Future<List<MaintenanceLogModel>> getMaintenanceLog(String machineId) async {
    try {
      final response = await apiClient.get('/stock/machines/$machineId/maintenance-log');

      if (response.data['ok'] == true) {
        return (response.data['maintenance_log'] as List)
            .map((json) => MaintenanceLogModel.fromJson(json))
            .toList();
      }
      throw ServerException('Failed to fetch maintenance log');
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error');
    }
  }

  /// Create maintenance log
  Future<MaintenanceLogModel> createMaintenanceLog({
    required String machineId,
    required String maintenanceType,
    String? description,
    double? cost,
    String? partsReplaced,
    DateTime? nextMaintenanceDate,
    String? notes,
  }) async {
    try {
      final response = await apiClient.post(
        '/stock/machines/$machineId/maintenance-log',
        data: {
          'maintenance_type': maintenanceType,
          if (description != null) 'description': description,
          if (cost != null) 'cost': cost,
          if (partsReplaced != null) 'parts_replaced': partsReplaced,
          if (nextMaintenanceDate != null)
            'next_maintenance_date': nextMaintenanceDate.toIso8601String(),
          if (notes != null) 'notes': notes,
        },
      );

      if (response.data['ok'] == true) {
        return MaintenanceLogModel.fromJson(response.data['log']);
      }
      throw ServerException('Failed to create maintenance log');
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error');
    }
  }

  /// Get stock summary
  Future<StockSummaryModel> getStockSummary({String? locationId}) async {
    try {
      final response = await apiClient.get(
        '/stock/reports/summary',
        queryParameters: locationId != null ? {'location_id': locationId} : null,
      );

      if (response.data['ok'] == true) {
        return StockSummaryModel.fromJson(response.data['summary']);
      }
      throw ServerException('Failed to fetch stock summary');
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error');
    }
  }
}
