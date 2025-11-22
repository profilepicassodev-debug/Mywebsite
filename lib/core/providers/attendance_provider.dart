import 'package:flutter/material.dart';
import 'dart:convert';
import '../models/attendance_model.dart';
import '../services/api_service.dart';

class AttendanceProvider extends ChangeNotifier {
  List<AttendanceModel> _attendances = [];
  bool _isLoading = false;
  String _errorMessage = '';

  // Getters
  List<AttendanceModel> get attendances => _attendances;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  
  // Get absent members (members who haven't attended in the last 5 days)
  List<AttendanceModel> get absentMembers {
    final fiveDaysAgo = DateTime.now().subtract(const Duration(days: 5));
    final activeMembers = <String, AttendanceModel>{};
    
    // Get all unique members from attendance records
    for (final attendance in _attendances) {
      if (attendance.memberId != null && attendance.memberId!.isNotEmpty) {
        if (!activeMembers.containsKey(attendance.memberId) ||
            attendance.date.isAfter(activeMembers[attendance.memberId]!.date)) {
          activeMembers[attendance.memberId!] = attendance;
        }
      }
    }
    
    // Filter members who haven't attended in the last 5 days
    return activeMembers.values
        .where((attendance) => attendance.date.isBefore(fiveDaysAgo))
        .toList();
  }

  // Fetch attendance from API
  Future<void> fetchAttendance() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final apiService = ApiService();
      final response = await apiService.get('/attendance');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final attendanceList = data is List ? data : (data['data'] ?? []);
        _attendances = attendanceList.map<AttendanceModel>((json) => AttendanceModel.fromJson(json)).toList();
      }
    } catch (e) {
      _errorMessage = 'Failed to load attendance: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Initialize with mock data (deprecated - use fetchAttendance)
  @Deprecated('Use fetchAttendance() instead')
  void initializeMockData() {
    _attendances = [
      AttendanceModel(
        id: 'a1',
        userId: '1',
        userName: 'John Doe',
        date: DateTime.now().subtract(const Duration(days: 1)),
        checkInTime: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
        checkOutTime: DateTime.now().subtract(const Duration(days: 1, hours: 1)),
        status: 'present',
        duration: 60,
      ),
      AttendanceModel(
        id: 'a2',
        userId: '2',
        userName: 'Jane Smith',
        date: DateTime.now().subtract(const Duration(days: 2)),
        checkInTime: DateTime.now().subtract(const Duration(days: 2, hours: 3)),
        checkOutTime: DateTime.now().subtract(const Duration(days: 2, hours: 1)),
        status: 'present',
        duration: 120,
      ),
      AttendanceModel(
        id: 'a3',
        userId: '3',
        userName: 'Mike Johnson',
        date: DateTime.now().subtract(const Duration(days: 3)),
        checkInTime: DateTime.now().subtract(const Duration(days: 3, hours: 4)),
        checkOutTime: null,
        status: 'present',
        duration: 0,
      ),
    ];
    notifyListeners();
  }

  // Add attendance
  void addAttendance(AttendanceModel attendance) {
    _attendances.add(attendance);
    notifyListeners();
  }

  // Update attendance
  void updateAttendance(AttendanceModel attendance) {
    final index = _attendances.indexWhere((a) => a.id == attendance.id);
    if (index != -1) {
      _attendances[index] = attendance;
      notifyListeners();
    }
  }

  // Check in
  void checkIn(String userId, String userName) {
    final attendance = AttendanceModel(
      id: 'a${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      userName: userName,
      date: DateTime.now(),
      checkInTime: DateTime.now(),
      checkOutTime: null,
      status: 'present',
      duration: 0,
    );
    
    _attendances.add(attendance);
    notifyListeners();
  }

  // Check out
  void checkOut(String userId) {
    final attendance = _attendances.firstWhere(
      (a) => a.userId == userId && a.checkOutTime == null,
      orElse: () => throw Exception('No active attendance found'),
    );
    
    final updatedAttendance = attendance.copyWith(
      checkOutTime: DateTime.now(),
      duration: DateTime.now().difference(attendance.checkInTime!).inMinutes,
    );
    
    updateAttendance(updatedAttendance);
  }

  // Get attendance by user
  List<AttendanceModel> getAttendanceByUser(String userId) {
    return _attendances.where((a) => a.userId == userId).toList();
  }

  // Get attendance by date
  List<AttendanceModel> getAttendanceByDate(DateTime date) {
    return _attendances.where((a) => 
      a.date.year == date.year &&
      a.date.month == date.month &&
      a.date.day == date.day
    ).toList();
  }

  // Get attendance statistics
  Map<String, dynamic> getAttendanceStats(String userId) {
    final userAttendances = getAttendanceByUser(userId);
    final totalDays = userAttendances.length;
    final presentDays = userAttendances.where((a) => a.status == 'present').length;
    final totalHours = userAttendances.fold(0, (sum, a) => sum + a.duration);
    
    return {
      'totalDays': totalDays,
      'presentDays': presentDays,
      'absentDays': totalDays - presentDays,
      'totalHours': totalHours,
      'averageHours': totalDays > 0 ? totalHours / totalDays : 0,
      'attendanceRate': totalDays > 0 ? (presentDays / totalDays) * 100 : 0,
    };
  }

  // Search attendances
  List<AttendanceModel> searchAttendances(String query) {
    if (query.isEmpty) return _attendances;
    
    return _attendances.where((attendance) {
      return attendance.userName.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  // Clear error
  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }
}
