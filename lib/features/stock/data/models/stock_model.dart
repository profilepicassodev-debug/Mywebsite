import 'package:freezed_annotation/freezed_annotation.dart';

part 'stock_model.freezed.dart';
part 'stock_model.g.dart';

@freezed
class StockCategoryModel with _$StockCategoryModel {
  const factory StockCategoryModel({
    required String id,
    required String name,
    String? description,
    String? icon,
    String? color,
    @JsonKey(name: 'location_id') String? locationId,
    @JsonKey(name: 'is_active') bool? isActive,
  }) = _StockCategoryModel;

  factory StockCategoryModel.fromJson(Map<String, dynamic> json) =>
      _$StockCategoryModelFromJson(json);
}

@freezed
class NutricareStockModel with _$NutricareStockModel {
  const factory NutricareStockModel({
    required String id,
    @JsonKey(name: 'category_id') String? categoryId,
    @JsonKey(name: 'item_name') required String itemName,
    @JsonKey(name: 'item_code') String? itemCode,
    String? description,
    required String unit,
    @JsonKey(name: 'current_quantity') required int currentQuantity,
    @JsonKey(name: 'minimum_quantity') required int minimumQuantity,
    @JsonKey(name: 'maximum_quantity') int? maximumQuantity,
    @JsonKey(name: 'unit_price') double? unitPrice,
    String? supplier,
    @JsonKey(name: 'last_restocked_date') DateTime? lastRestockedDate,
    @JsonKey(name: 'expiry_date') DateTime? expiryDate,
    @JsonKey(name: 'location_id') String? locationId,
    @JsonKey(name: 'is_active') bool? isActive,
  }) = _NutricareStockModel;

  factory NutricareStockModel.fromJson(Map<String, dynamic> json) =>
      _$NutricareStockModelFromJson(json);

  bool get isLowStock => currentQuantity <= minimumQuantity;
  String get stockStatus {
    if (currentQuantity == 0) return 'Out of Stock';
    if (isLowStock) return 'Low Stock';
    return 'In Stock';
  }
}

@freezed
class HousekeepingStockModel with _$HousekeepingStockModel {
  const factory HousekeepingStockModel({
    required String id,
    @JsonKey(name: 'category_id') String? categoryId,
    @JsonKey(name: 'item_name') required String itemName,
    @JsonKey(name: 'item_code') String? itemCode,
    String? description,
    required String unit,
    @JsonKey(name: 'current_quantity') required int currentQuantity,
    @JsonKey(name: 'minimum_quantity') required int minimumQuantity,
    @JsonKey(name: 'maximum_quantity') int? maximumQuantity,
    @JsonKey(name: 'unit_price') double? unitPrice,
    String? supplier,
    @JsonKey(name: 'last_restocked_date') DateTime? lastRestockedDate,
    @JsonKey(name: 'location_id') String? locationId,
    @JsonKey(name: 'is_active') bool? isActive,
  }) = _HousekeepingStockModel;

  factory HousekeepingStockModel.fromJson(Map<String, dynamic> json) =>
      _$HousekeepingStockModelFromJson(json);

  bool get isLowStock => currentQuantity <= minimumQuantity;
}

@freezed
class MachineStockModel with _$MachineStockModel {
  const factory MachineStockModel({
    required String id,
    @JsonKey(name: 'category_id') String? categoryId,
    @JsonKey(name: 'equipment_name') required String equipmentName,
    @JsonKey(name: 'equipment_code') String? equipmentCode,
    String? brand,
    String? model,
    @JsonKey(name: 'serial_number') String? serialNumber,
    @JsonKey(name: 'purchase_date') DateTime? purchaseDate,
    @JsonKey(name: 'purchase_price') double? purchasePrice,
    @JsonKey(name: 'warranty_expiry_date') DateTime? warrantyExpiryDate,
    required String condition,
    @JsonKey(name: 'maintenance_schedule') String? maintenanceSchedule,
    @JsonKey(name: 'last_maintenance_date') DateTime? lastMaintenanceDate,
    @JsonKey(name: 'next_maintenance_date') DateTime? nextMaintenanceDate,
    @JsonKey(name: 'maintenance_notes') String? maintenanceNotes,
    @JsonKey(name: 'location_id') String? locationId,
    @JsonKey(name: 'assigned_to') String? assignedTo,
    @JsonKey(name: 'is_active') bool? isActive,
  }) = _MachineStockModel;

  factory MachineStockModel.fromJson(Map<String, dynamic> json) =>
      _$MachineStockModelFromJson(json);

  bool get needsMaintenance {
    if (nextMaintenanceDate == null) return false;
    return nextMaintenanceDate!.isBefore(DateTime.now().add(const Duration(days: 7)));
  }
}

@freezed
class MaintenanceLogModel with _$MaintenanceLogModel {
  const factory MaintenanceLogModel({
    required String id,
    @JsonKey(name: 'machine_id') required String machineId,
    @JsonKey(name: 'maintenance_type') required String maintenanceType,
    String? description,
    @JsonKey(name: 'performed_by') String? performedBy,
    @JsonKey(name: 'performed_at') required DateTime performedAt,
    double? cost,
    @JsonKey(name: 'parts_replaced') String? partsReplaced,
    @JsonKey(name: 'next_maintenance_date') DateTime? nextMaintenanceDate,
    String? notes,
  }) = _MaintenanceLogModel;

  factory MaintenanceLogModel.fromJson(Map<String, dynamic> json) =>
      _$MaintenanceLogModelFromJson(json);
}

@freezed
class StockSummaryModel with _$StockSummaryModel {
  const factory StockSummaryModel({
    @JsonKey(name: 'gym_stock') required int gymStock,
    @JsonKey(name: 'nutricare_stock') required int nutricareStock,
    @JsonKey(name: 'housekeeping_stock') required int housekeepingStock,
    @JsonKey(name: 'machine_stock') required int machineStock,
    @JsonKey(name: 'cafe_stock') required int cafeStock,
    @JsonKey(name: 'total_items') required int totalItems,
    @JsonKey(name: 'low_stock_items') required int lowStockItems,
  }) = _StockSummaryModel;

  factory StockSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$StockSummaryModelFromJson(json);
}
