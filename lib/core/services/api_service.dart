import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:thexl_gym/core/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String get baseUrl => AppConstants.apiUrl;
  
  Future<Map<String, String>> _getHeaders({bool includeAuth = true}) async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    
    if (includeAuth) {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppConstants.userTokenKey);
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    
    return headers;
  }

  Future<http.Response> get(String endpoint, {Map<String, String>? queryParams}) async {
    try {
      final uri = Uri.parse('$baseUrl$endpoint').replace(
        queryParameters: queryParams,
      );
      
      final response = await http.get(
        uri,
        headers: await _getHeaders(),
      ).timeout(AppConstants.apiTimeout);
      
      return response;
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<http.Response> post(String endpoint, {Map<String, dynamic>? body}) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl$endpoint'),
        headers: await _getHeaders(),
        body: body != null ? jsonEncode(body) : null,
      ).timeout(AppConstants.apiTimeout);
      
      return response;
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<http.Response> patch(String endpoint, {Map<String, dynamic>? body}) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl$endpoint'),
        headers: await _getHeaders(),
        body: body != null ? jsonEncode(body) : null,
      ).timeout(AppConstants.apiTimeout);
      
      return response;
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<http.Response> delete(String endpoint) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl$endpoint'),
        headers: await _getHeaders(),
      ).timeout(AppConstants.apiTimeout);
      
      return response;
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Handle API response
  Map<String, dynamic> handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) {
        return {'success': true};
      }
      return jsonDecode(response.body);
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'API request failed');
    }
  }
}

// Members API
class MembersApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getAll({Map<String, String>? params}) async {
    final response = await _api.get('/members', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<Map<String, dynamic>> getById(String id) async {
    final response = await _api.get('/members/$id');
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> data) async {
    final response = await _api.post('/members', body: data);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> update(String id, Map<String, dynamic> data) async {
    final response = await _api.patch('/members/$id', body: data);
    return _api.handleResponse(response);
  }

  Future<void> delete(String id) async {
    await _api.delete('/members/$id');
  }
}

// Staff API
class StaffApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getAll({Map<String, String>? params}) async {
    final response = await _api.get('/staff', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<Map<String, dynamic>> getById(String id) async {
    final response = await _api.get('/staff/$id');
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> data) async {
    final response = await _api.post('/staff', body: data);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> update(String id, Map<String, dynamic> data) async {
    final response = await _api.patch('/staff/$id', body: data);
    return _api.handleResponse(response);
  }

  Future<void> delete(String id) async {
    await _api.delete('/staff/$id');
  }
}

// Attendance API
class AttendanceApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getAll({Map<String, String>? params}) async {
    final response = await _api.get('/attendance', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> data) async {
    final response = await _api.post('/attendance', body: data);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> update(String id, Map<String, dynamic> data) async {
    final response = await _api.patch('/attendance/$id', body: data);
    return _api.handleResponse(response);
  }
}

// Bookings API
class BookingsApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getAll({Map<String, String>? params}) async {
    final response = await _api.get('/bookings', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> data) async {
    final response = await _api.post('/bookings', body: data);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> cancel(String id) async {
    final response = await _api.delete('/bookings/$id');
    return _api.handleResponse(response);
  }
}

// Classes API
class ClassesApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getAll({Map<String, String>? params}) async {
    final response = await _api.get('/classes', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<Map<String, dynamic>> getById(String id) async {
    final response = await _api.get('/classes/$id');
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> data) async {
    final response = await _api.post('/classes', body: data);
    return _api.handleResponse(response);
  }
}

// Payments API
class PaymentsApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getAll({Map<String, String>? params}) async {
    final response = await _api.get('/payments', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> data) async {
    final response = await _api.post('/payments', body: data);
    return _api.handleResponse(response);
  }
}

// Enquiries API
class EnquiriesApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getAll({Map<String, String>? params}) async {
    final response = await _api.get('/enquiries', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> data) async {
    final response = await _api.post('/enquiries', body: data);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> update(String id, Map<String, dynamic> data) async {
    final response = await _api.patch('/enquiries/$id', body: data);
    return _api.handleResponse(response);
  }
}

// Diet/Nutrition API
class DietApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getAll({Map<String, String>? params}) async {
    final response = await _api.get('/nutrition/plans', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> data) async {
    final response = await _api.post('/nutrition/plans', body: data);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> update(String id, Map<String, dynamic> data) async {
    final response = await _api.patch('/nutrition/plans/$id', body: data);
    return _api.handleResponse(response);
  }
}

// Accountant API
class AccountantApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getPTSessions({Map<String, String>? params}) async {
    final response = await _api.get('/accountant/pt_sessions', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<List<dynamic>> getStaffAttendance({Map<String, String>? params}) async {
    final response = await _api.get('/accountant/staff_attendance', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<List<dynamic>> getCashHandover({Map<String, String>? params}) async {
    final response = await _api.get('/accountant/cash-handover', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<Map<String, dynamic>> createCashHandover(Map<String, dynamic> data) async {
    final response = await _api.post('/accountant/cash-handover', body: data);
    return _api.handleResponse(response);
  }

  Future<List<dynamic>> getMonthlySales({Map<String, String>? params}) async {
    final response = await _api.get('/accountant/monthly_sales', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<List<dynamic>> getExpenses({Map<String, String>? params}) async {
    final response = await _api.get('/accountant/expenses', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }
}

// Front Desk API
class FrontDeskApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getEnquiries({Map<String, String>? params}) async {
    final response = await _api.get('/enquiries', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<Map<String, dynamic>> createEnquiry(Map<String, dynamic> data) async {
    final response = await _api.post('/enquiries', body: data);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> assignCall(String enquiryId, Map<String, dynamic> data) async {
    final response = await _api.post('/front-desk/call-assignments', body: {
      'enquiry_id': enquiryId,
      ...data,
    });
    return _api.handleResponse(response);
  }
}

// Nutritionist API
class NutritionistApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getAppointments({Map<String, String>? params}) async {
    final response = await _api.get('/nutrition/appointments', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<List<dynamic>> getPendingMembers() async {
    final response = await _api.get('/nutrition/pending-members');
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<List<dynamic>> getNutritionPlans() async {
    final response = await _api.get('/nutrition/plans');
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<Map<String, dynamic>> createAppointment(Map<String, dynamic> data) async {
    final response = await _api.post('/nutrition/appointments', body: data);
    return _api.handleResponse(response);
  }
}

// Trainer API
class TrainerApi {
  final ApiService _api = ApiService();

  Future<Map<String, dynamic>> getProfile() async {
    final response = await _api.get('/trainer/profile');
    return _api.handleResponse(response);
  }

  Future<List<dynamic>> getActivePT() async {
    final response = await _api.get('/trainer/active_pt');
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<List<dynamic>> getPTTarget() async {
    final response = await _api.get('/trainer/pt_target');
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }
}

// PT Manager API
class PTManagerApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getSessions({Map<String, String>? params}) async {
    final response = await _api.get('/pt_manager/sessions', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<List<dynamic>> getPTTargets() async {
    final response = await _api.get('/pt_manager/pt_targets');
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<List<dynamic>> getPTTrials() async {
    final response = await _api.get('/pt_manager/pt_trials');
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<List<dynamic>> getMassageTherapists() async {
    final response = await _api.get('/pt_manager/massage_therapists');
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<List<dynamic>> getAppointmentSlots({Map<String, String>? params}) async {
    final response = await _api.get('/pt_manager/appointment_slots', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<Map<String, dynamic>> createAppointmentSlot(Map<String, dynamic> data) async {
    final response = await _api.post('/pt_manager/appointment_slots', body: data);
    return _api.handleResponse(response);
  }

  Future<List<dynamic>> getMassageFeedback() async {
    final response = await _api.get('/pt_manager/massage_feedback');
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }
}

// Maintenance API
class MaintenanceApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getVendors() async {
    final response = await _api.get('/maintenance/vendors');
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<List<dynamic>> getReports() async {
    final response = await _api.get('/maintenance/reports');
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<List<dynamic>> getChecklists() async {
    final response = await _api.get('/maintenance/checklists');
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<Map<String, dynamic>> createChecklist(Map<String, dynamic> data) async {
    final response = await _api.post('/maintenance/checklists', body: data);
    return _api.handleResponse(response);
  }
}

// Cafe API
class CafeApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getMenu() async {
    final response = await _api.get('/cafe/menu');
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<List<dynamic>> getOrders({Map<String, String>? params}) async {
    final response = await _api.get('/cafe/orders', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<List<dynamic>> getStock() async {
    final response = await _api.get('/cafe/stock');
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> data) async {
    final response = await _api.post('/cafe/orders', body: data);
    return _api.handleResponse(response);
  }
}

// HRM API
class HRMApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getSalary() async {
    final response = await _api.get('/hrm/salary');
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<List<dynamic>> getOfferLetters() async {
    final response = await _api.get('/hrm/offer_letters');
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<List<dynamic>> getAppointmentLetters() async {
    final response = await _api.get('/hrm/appointment_letters');
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }
}

// Back Office API
class BackOfficeApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getThumbAttendance({Map<String, String>? params}) async {
    final response = await _api.get('/back-office/thumb-attendance', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<List<dynamic>> getDailyFollowupReport() async {
    final response = await _api.get('/back-office/daily-followup-report');
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<List<dynamic>> getSwimmingTasks() async {
    final response = await _api.get('/back-office/swimming-tasks');
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }
}

// Floor Supervisor API
class FloorSupervisorApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getLeaveApplications({Map<String, String>? params}) async {
    final response = await _api.get('/trainer/leave_applications', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<Map<String, dynamic>> updateLeaveStatus(String id, Map<String, dynamic> data) async {
    final response = await _api.patch('/trainer/leave_applications/$id/approve', body: data);
    return _api.handleResponse(response);
  }
}

// Housekeeping API
class HousekeepingApi {
  final ApiService _api = ApiService();

  Future<Map<String, dynamic>> getStats() async {
    final response = await _api.get('/housekeeping/stats');
    return _api.handleResponse(response);
  }

  Future<List<dynamic>> getReports() async {
    final response = await _api.get('/housekeeping/reports');
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }
}

// Assistant Manager API
class AssistantManagerApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getMembers() async {
    final response = await _api.get('/members');
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<List<dynamic>> getStaff() async {
    final response = await _api.get('/staff');
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<List<dynamic>> getReports() async {
    final response = await _api.get('/assistant-manager/reports');
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }
}

// Operations API
class OperationsApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getReports() async {
    final response = await _api.get('/operations/reports');
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }
}

// Analytics API
class AnalyticsApi {
  final ApiService _api = ApiService();

  Future<Map<String, dynamic>> getDashboard({Map<String, String>? params}) async {
    final response = await _api.get('/admin/analytics', queryParams: params);
    return _api.handleResponse(response);
  }
}

// CrossFit Studio API
class CrossfitStudioApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getClasses({Map<String, String>? params}) async {
    final response = await _api.get('/crossfit_studio/classes', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<List<dynamic>> getTodaysClasses() async {
    final response = await _api.get('/crossfit_studio/classes/today');
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<Map<String, dynamic>> getClassDetails(String classId) async {
    final response = await _api.get('/crossfit_studio/classes/$classId');
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> createClass(Map<String, dynamic> data) async {
    final response = await _api.post('/crossfit_studio/classes', body: data);
    return _api.handleResponse(response);
  }

  Future<List<dynamic>> getBookings({Map<String, String>? params}) async {
    final response = await _api.get('/crossfit_studio/bookings', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<Map<String, dynamic>> createBooking(Map<String, dynamic> data) async {
    final response = await _api.post('/crossfit_studio/bookings', body: data);
    return _api.handleResponse(response);
  }

  Future<List<dynamic>> getInstructors() async {
    final response = await _api.get('/crossfit_studio/instructors');
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<List<dynamic>> getEquipmentMaintenance({Map<String, String>? params}) async {
    final response = await _api.get('/crossfit_studio/equipment/maintenance', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<Map<String, dynamic>> createMaintenanceRequest(Map<String, dynamic> data) async {
    final response = await _api.post('/crossfit_studio/equipment/maintenance', body: data);
    return _api.handleResponse(response);
  }
}

// Export all APIs
final membersApi = MembersApi();
final staffApi = StaffApi();
final attendanceApi = AttendanceApi();
final bookingsApi = BookingsApi();
final classesApi = ClassesApi();
final paymentsApi = PaymentsApi();
final enquiriesApi = EnquiriesApi();
final dietApi = DietApi();
final accountantApi = AccountantApi();
final frontDeskApi = FrontDeskApi();
final nutritionistApi = NutritionistApi();
final trainerApi = TrainerApi();
final ptManagerApi = PTManagerApi();
final maintenanceApi = MaintenanceApi();
final cafeApi = CafeApi();
final hrmApi = HRMApi();
final backOfficeApi = BackOfficeApi();
final floorSupervisorApi = FloorSupervisorApi();
final housekeepingApi = HousekeepingApi();
final assistantManagerApi = AssistantManagerApi();
final operationsApi = OperationsApi();
final analyticsApi = AnalyticsApi();
final crossfitStudioApi = CrossfitStudioApi();

