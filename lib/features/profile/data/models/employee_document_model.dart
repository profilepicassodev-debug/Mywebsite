import 'package:freezed_annotation/freezed_annotation.dart';

part 'employee_document_model.freezed.dart';
part 'employee_document_model.g.dart';

@freezed
class EmployeeDocumentModel with _$EmployeeDocumentModel {
  const EmployeeDocumentModel._();

  const factory EmployeeDocumentModel({
    required String id,
    @JsonKey(name: 'employee_id') required String employeeId,
    @JsonKey(name: 'document_type') required String documentType,
    @JsonKey(name: 'document_name') required String documentName,
    @JsonKey(name: 'document_url') required String documentUrl,
    @JsonKey(name: 'file_size') int? fileSize,
    @JsonKey(name: 'mime_type') String? mimeType,
    @JsonKey(name: 'uploaded_at') required DateTime uploadedAt,
    @JsonKey(name: 'uploaded_by') String? uploadedBy,
    bool? verified,
    @JsonKey(name: 'verified_at') DateTime? verifiedAt,
    @JsonKey(name: 'verified_by') String? verifiedBy,
    String? notes,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _EmployeeDocumentModel;

  factory EmployeeDocumentModel.fromJson(Map<String, dynamic> json) =>
      _$EmployeeDocumentModelFromJson(json);

  String get documentTypeLabel {
    switch (documentType) {
      case 'aadhar':
        return 'Aadhar Card';
      case 'pan':
        return 'PAN Card';
      case 'certificate':
        return 'Certificate';
      case 'degree':
        return 'Degree';
      case 'experience':
        return 'Experience Letter';
      case 'photo_id':
        return 'Photo ID';
      case 'address_proof':
        return 'Address Proof';
      case 'bank_details':
        return 'Bank Details';
      default:
        return documentType;
    }
  }

  String get fileSizeFormatted {
    if (fileSize == null) return 'Unknown';
    if (fileSize! < 1024) return '$fileSize B';
    if (fileSize! < 1024 * 1024) return '${(fileSize! / 1024).toStringAsFixed(1)} KB';
    return '${(fileSize! / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  bool get isVerified => verified == true;
}

@freezed
class EmployeeAppreciationModel with _$EmployeeAppreciationModel {
  const EmployeeAppreciationModel._();

  const factory EmployeeAppreciationModel({
    required String id,
    @JsonKey(name: 'employee_id') required String employeeId,
    @JsonKey(name: 'appreciation_type') required String appreciationType,
    required String title,
    String? description,
    double? amount,
    @JsonKey(name: 'certificate_url') String? certificateUrl,
    @JsonKey(name: 'given_by') String? givenBy,
    @JsonKey(name: 'given_at') required DateTime givenAt,
    @JsonKey(name: 'announcement_made') bool? announcementMade,
    bool? public,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _EmployeeAppreciationModel;

  factory EmployeeAppreciationModel.fromJson(Map<String, dynamic> json) =>
      _$EmployeeAppreciationModelFromJson(json);

  String get appreciationTypeLabel {
    switch (appreciationType) {
      case 'award':
        return 'Award';
      case 'recognition':
        return 'Recognition';
      case 'bonus':
        return 'Bonus';
      case 'certificate':
        return 'Certificate';
      case 'appreciation_letter':
        return 'Appreciation Letter';
      case 'employee_of_month':
        return 'Employee of the Month';
      case 'performance_bonus':
        return 'Performance Bonus';
      default:
        return appreciationType;
    }
  }

  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(givenAt);

    if (difference.inDays > 365) {
      return '${(difference.inDays / 365).floor()}y ago';
    } else if (difference.inDays > 30) {
      return '${(difference.inDays / 30).floor()}mo ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else {
      return 'Today';
    }
  }
}

@freezed
class EmployeeRemarkModel with _$EmployeeRemarkModel {
  const EmployeeRemarkModel._();

  const factory EmployeeRemarkModel({
    required String id,
    @JsonKey(name: 'employee_id') required String employeeId,
    @JsonKey(name: 'remark_type') required String remarkType,
    required String remark,
    String? severity,
    @JsonKey(name: 'created_by') String? createdBy,
    @JsonKey(name: 'is_private') bool? isPrivate,
    @JsonKey(name: 'action_required') bool? actionRequired,
    @JsonKey(name: 'action_taken') bool? actionTaken,
    @JsonKey(name: 'action_notes') String? actionNotes,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _EmployeeRemarkModel;

  factory EmployeeRemarkModel.fromJson(Map<String, dynamic> json) =>
      _$EmployeeRemarkModelFromJson(json);

  String get remarkTypeLabel {
    switch (remarkType) {
      case 'positive':
        return 'Positive';
      case 'negative':
        return 'Negative';
      case 'neutral':
        return 'Neutral';
      case 'warning':
        return 'Warning';
      case 'feedback':
        return 'Feedback';
      default:
        return remarkType;
    }
  }

  String get severityLabel {
    switch (severity) {
      case 'low':
        return 'Low';
      case 'medium':
        return 'Medium';
      case 'high':
        return 'High';
      case 'critical':
        return 'Critical';
      default:
        return 'Normal';
    }
  }
}

@freezed
class AttendanceSummaryModel with _$AttendanceSummaryModel {
  const factory AttendanceSummaryModel({
    required int month,
    required int year,
    @JsonKey(name: 'total_days') required int totalDays,
    @JsonKey(name: 'total_hours') required double totalHours,
    @JsonKey(name: 'average_hours_per_day') required double averageHoursPerDay,
    @JsonKey(name: 'late_count') required int lateCount,
    @JsonKey(name: 'attendance_records') required List<AttendanceRecordModel> attendanceRecords,
  }) = _AttendanceSummaryModel;

  factory AttendanceSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$AttendanceSummaryModelFromJson(json);
}

@freezed
class AttendanceRecordModel with _$AttendanceRecordModel {
  const factory AttendanceRecordModel({
    required String id,
    @JsonKey(name: 'check_in') required DateTime checkIn,
    @JsonKey(name: 'check_out') DateTime? checkOut,
    String? notes,
  }) = _AttendanceRecordModel;

  factory AttendanceRecordModel.fromJson(Map<String, dynamic> json) =>
      _$AttendanceRecordModelFromJson(json);
}
