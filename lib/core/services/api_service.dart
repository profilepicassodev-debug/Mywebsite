import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:thexl_gym/core/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String get baseUrl => AppConstants.apiUrl;

  /// Normalize legacy / UI-friendly endpoint paths to backend FastAPI routes.
  /// This allows older mobile pages (using kebab-case prefixes) to keep working.
  String _normalizeEndpoint(String endpoint) {
    var e = endpoint;
    if (!e.startsWith('/')) return e;

    // Prefix normalization
    if (e.startsWith('/pt-manager')) {
      e = '/pt_manager${e.substring('/pt-manager'.length)}';
    }
    if (e.startsWith('/front-desk')) {
      e = '/front_desk${e.substring('/front-desk'.length)}';
    }
    if (e.startsWith('/back-office')) {
      e = '/back_office${e.substring('/back-office'.length)}';
    }

    // Some older screens use /nutritionist/* even though backend router is /nutrition/*
    if (e.startsWith('/nutritionist/')) {
      e = '/nutrition/${e.substring('/nutritionist/'.length)}';
    }

    // Operations: normalize known kebab-case routes
    e = e.replaceAll('/operations/monthly-sales', '/operations/monthly_sales');
    e = e.replaceAll('/operations/department-sales-report', '/operations/department_sales_report');
    e = e.replaceAll('/operations/back-office-targets', '/operations/back_office/targets');
    e = e.replaceAll('/operations/back-office-performance', '/operations/back_office/performance');

    // If we normalized to front_desk/back_office/nutrition, convert remaining dashes to underscores
    // because backend uses snake_case for most paths.
    if (e.startsWith('/front_desk/') || e.startsWith('/back_office/') || e.startsWith('/nutrition/')) {
      e = e.replaceAll('-', '_');
    }

    return e;
  }
  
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
      final normalized = _normalizeEndpoint(endpoint);
      final uri = Uri.parse('$baseUrl$normalized').replace(
        queryParameters: queryParams,
      );
      
      final headers = await _getHeaders();
      print('🌐 [GET] ${uri.toString()}');
      print('📤 Headers: ${headers.keys.join(", ")}');
      
      final response = await http.get(
        uri,
        headers: headers,
      ).timeout(AppConstants.apiTimeout);
      
      _logResponse('GET', uri.toString(), response);
      
      return response;
    } catch (e) {
      print('❌ [GET] Network Error: $endpoint - $e');
      throw Exception('Network error: $e');
    }
  }

  Future<http.Response> post(String endpoint, {Map<String, dynamic>? body, Map<String, String>? queryParams}) async {
    try {
      final normalized = _normalizeEndpoint(endpoint);
      final uri = Uri.parse('$baseUrl$normalized').replace(
        queryParameters: queryParams,
      );
      final headers = await _getHeaders();
      final bodyJson = body != null ? jsonEncode(body) : null;
      
      print('🌐 [POST] ${uri.toString()}');
      print('📤 Headers: ${headers.keys.join(", ")}');
      if (bodyJson != null) {
        print('📦 Body: ${bodyJson.length > 500 ? bodyJson.substring(0, 500) + "..." : bodyJson}');
      }
      
      final response = await http.post(
        uri,
        headers: headers,
        body: bodyJson,
      ).timeout(AppConstants.apiTimeout);
      
      _logResponse('POST', uri.toString(), response);
      
      return response;
    } catch (e) {
      print('❌ [POST] Network Error: $endpoint - $e');
      throw Exception('Network error: $e');
    }
  }

  Future<http.Response> patch(String endpoint, {Map<String, dynamic>? body, Map<String, String>? queryParams}) async {
    try {
      final normalized = _normalizeEndpoint(endpoint);
      final uri = Uri.parse('$baseUrl$normalized').replace(
        queryParameters: queryParams,
      );
      final headers = await _getHeaders();
      final bodyJson = body != null ? jsonEncode(body) : null;
      
      print('🌐 [PATCH] ${uri.toString()}');
      print('📤 Headers: ${headers.keys.join(", ")}');
      if (bodyJson != null) {
        print('📦 Body: ${bodyJson.length > 500 ? bodyJson.substring(0, 500) + "..." : bodyJson}');
      }
      
      final response = await http.patch(
        uri,
        headers: headers,
        body: bodyJson,
      ).timeout(AppConstants.apiTimeout);
      
      _logResponse('PATCH', uri.toString(), response);
      
      return response;
    } catch (e) {
      print('❌ [PATCH] Network Error: $endpoint - $e');
      throw Exception('Network error: $e');
    }
  }

  Future<http.Response> put(String endpoint, {Map<String, dynamic>? body, Map<String, String>? queryParams}) async {
    try {
      final normalized = _normalizeEndpoint(endpoint);
      final uri = Uri.parse('$baseUrl$normalized').replace(
        queryParameters: queryParams,
      );
      final headers = await _getHeaders();
      final bodyJson = body != null ? jsonEncode(body) : null;
      
      print('🌐 [PUT] ${uri.toString()}');
      print('📤 Headers: ${headers.keys.join(", ")}');
      if (bodyJson != null) {
        print('📦 Body: ${bodyJson.length > 500 ? bodyJson.substring(0, 500) + "..." : bodyJson}');
      }
      
      final response = await http.put(
        uri,
        headers: headers,
        body: bodyJson,
      ).timeout(AppConstants.apiTimeout);
      
      _logResponse('PUT', uri.toString(), response);
      
      return response;
    } catch (e) {
      print('❌ [PUT] Network Error: $endpoint - $e');
      throw Exception('Network error: $e');
    }
  }

  Future<http.Response> delete(String endpoint, {Map<String, String>? queryParams}) async {
    try {
      final normalized = _normalizeEndpoint(endpoint);
      final uri = Uri.parse('$baseUrl$normalized').replace(
        queryParameters: queryParams,
      );
      final headers = await _getHeaders();
      
      print('🌐 [DELETE] ${uri.toString()}');
      print('📤 Headers: ${headers.keys.join(", ")}');
      
      final response = await http.delete(
        uri,
        headers: headers,
      ).timeout(AppConstants.apiTimeout);
      
      _logResponse('DELETE', uri.toString(), response);
      
      return response;
    } catch (e) {
      print('❌ [DELETE] Network Error: $endpoint - $e');
      throw Exception('Network error: $e');
    }
  }

  // Log HTTP response with detailed information
  void _logResponse(String method, String url, http.Response response) {
    final statusCode = response.statusCode;
    final statusEmoji = statusCode >= 200 && statusCode < 300 
        ? '✅' 
        : statusCode >= 400 && statusCode < 500 
            ? '⚠️' 
            : '❌';
    
    print('$statusEmoji [$method] ${statusCode} ${_getStatusText(statusCode)} - $url');
    
    if (statusCode >= 400) {
      print('📥 Response Body: ${response.body.length > 1000 ? response.body.substring(0, 1000) + "..." : response.body}');
      print('📋 Response Headers: ${response.headers.toString()}');
      
      // Detailed error messages
      switch (statusCode) {
        case 400:
          print('🔴 Bad Request (400) - Invalid request parameters');
          break;
        case 401:
          print('🔴 Unauthorized (401) - Authentication token missing or invalid');
          break;
        case 403:
          print('🔴 Forbidden (403) - Access denied. Insufficient permissions');
          break;
        case 404:
          print('🔴 Not Found (404) - Endpoint does not exist: $url');
          break;
        case 405:
          print('🔴 Method Not Allowed (405) - HTTP method not supported for this endpoint');
          break;
        case 408:
          print('🔴 Request Timeout (408) - Server timed out waiting for request');
          break;
        case 409:
          print('🔴 Conflict (409) - Resource conflict detected');
          break;
        case 422:
          print('🔴 Unprocessable Entity (422) - Validation error');
          break;
        case 429:
          print('🔴 Too Many Requests (429) - Rate limit exceeded');
          break;
        case 500:
          print('🔴 Internal Server Error (500) - Server encountered an error');
          break;
        case 502:
          print('🔴 Bad Gateway (502) - Invalid response from upstream server');
          break;
        case 503:
          print('🔴 Service Unavailable (503) - Server temporarily unavailable');
          break;
        case 504:
          print('🔴 Gateway Timeout (504) - Upstream server timeout');
          break;
        default:
          if (statusCode >= 500) {
            print('🔴 Server Error ($statusCode) - Backend issue');
          } else if (statusCode >= 400) {
            print('🔴 Client Error ($statusCode) - Request issue');
          }
      }
    } else if (statusCode >= 200 && statusCode < 300) {
      print('📥 Response Size: ${response.body.length} bytes');
      if (response.body.isNotEmpty && response.body.length < 500) {
        print('📥 Response Preview: ${response.body}');
      }
    }
  }
  
  String _getStatusText(int statusCode) {
    switch (statusCode) {
      case 200: return 'OK';
      case 201: return 'Created';
      case 204: return 'No Content';
      case 400: return 'Bad Request';
      case 401: return 'Unauthorized';
      case 403: return 'Forbidden';
      case 404: return 'Not Found';
      case 405: return 'Method Not Allowed';
      case 408: return 'Request Timeout';
      case 409: return 'Conflict';
      case 422: return 'Unprocessable Entity';
      case 429: return 'Too Many Requests';
      case 500: return 'Internal Server Error';
      case 502: return 'Bad Gateway';
      case 503: return 'Service Unavailable';
      case 504: return 'Gateway Timeout';
      default: return 'Unknown';
    }
  }

  // Handle API response with better error handling
  Map<String, dynamic> handleResponse(http.Response response) {
    final statusCode = response.statusCode;
    
    if (statusCode >= 200 && statusCode < 300) {
      if (response.body.isEmpty) {
        return {'success': true, 'data': []};
      }
      try {
        final data = jsonDecode(response.body);
        return data is Map<String, dynamic> ? data : {'data': data};
      } catch (e) {
        print('❌ JSON decode error: $e');
        print('📥 Raw response: ${response.body}');
        return {'success': false, 'error': 'Failed to parse response', 'data': []};
      }
    } else {
      // Error responses are already logged in _logResponse
      try {
        final error = jsonDecode(response.body);
        final errorMessage = error['message'] ?? error['detail'] ?? error['error'] ?? 'API request failed';
        throw Exception('[$statusCode] $errorMessage');
      } catch (e) {
        if (e.toString().contains('[')) {
          rethrow;
        }
        throw Exception('API request failed: $statusCode');
      }
    }
  }
}

// Members API
class MembersApi {
  final ApiService _api = ApiService();

  Future<dynamic> getAll({Map<String, String>? params}) async {
    try {
      print('📡 MembersApi.getAll() called with params: $params');
      final response = await _api.get('/members', queryParams: params);
      final data = _api.handleResponse(response);
      print('✅ MembersApi: Response type: ${data.runtimeType}');
      return data; // Return raw data, let caller handle parsing
    } catch (e) {
      print('❌ MembersApi.getAll() error: $e');
      rethrow;
    }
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

  Future<Map<String, dynamic>> getCount({Map<String, String>? params}) async {
    final response = await _api.get('/members/count', queryParams: params);
    return _api.handleResponse(response);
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
    // Backend: POST /attendance/event
    final response = await _api.post('/attendance/event', body: data);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> update(String id, Map<String, dynamic> data) async {
    // Backend does not expose PATCH /attendance/{id}
    return <String, dynamic>{'ok': true};
  }

  Future<Map<String, dynamic>> postEvent(Map<String, dynamic> data) async {
    final response = await _api.post('/attendance/event', body: data);
    return _api.handleResponse(response);
  }
}

// Bookings API
class BookingsApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getAll({Map<String, String>? params}) async {
    // Try enhanced bookings endpoint first, fallback to regular bookings
    try {
      final response = await _api.get('/bookings_enhanced', queryParams: params);
      final data = _api.handleResponse(response);
      if (data is List) return (data as List).cast<dynamic>();
      if (data is Map && data['data'] is List) return (data['data'] as List).cast<dynamic>();
      return <dynamic>[];
    } catch (e) {
      // Fallback to regular bookings endpoint
      final response = await _api.get('/bookings', queryParams: params);
      final data = _api.handleResponse(response);
      if (data is List) return (data as List).cast<dynamic>();
      if (data is Map && data['data'] is List) return (data['data'] as List).cast<dynamic>();
      return <dynamic>[];
    }
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> data) async {
    // Use enhanced bookings endpoint
    final response = await _api.post('/bookings_enhanced', body: data);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> getById(String id) async {
    final response = await _api.get('/bookings/$id');
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> update(String id, Map<String, dynamic> data) async {
    final response = await _api.patch('/bookings/$id', body: data);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> cancel(String id) async {
    // Use enhanced bookings endpoint
    try {
      final response = await _api.delete('/bookings_enhanced/$id');
      return _api.handleResponse(response);
    } catch (e) {
      // Fallback to regular bookings endpoint
      final response = await _api.delete('/bookings/$id');
      return _api.handleResponse(response);
    }
  }

  Future<Map<String, dynamic>> checkAvailability({
    required String serviceType,
    required String bookingDate,
    String? locationId,
    String? therapistId,
  }) async {
    final params = <String, String>{
      'service_type': serviceType,
      'booking_date': bookingDate,
    };
    if (locationId != null) params['location_id'] = locationId;
    if (therapistId != null) params['therapist_id'] = therapistId;
    
    final response = await _api.get('/bookings_enhanced/availability', queryParams: params);
    return _api.handleResponse(response);
  }

  Future<List<dynamic>> getAvailableServices({String? locationId}) async {
    final params = <String, String>{};
    if (locationId != null) params['location_id'] = locationId;
    
    final response = await _api.get('/bookings_enhanced/member/available-services', queryParams: params);
    final data = _api.handleResponse(response);
    if (data is List) return (data as List).cast<dynamic>();
    if (data is Map && data['data'] is List) return (data['data'] as List).cast<dynamic>();
    return <dynamic>[];
  }

  Future<List<dynamic>> getSlots({Map<String, String>? params}) async {
    // Use availability endpoint for members to get available slots with booking counts
    if (params != null && params.containsKey('service_type') && params.containsKey('date')) {
      try {
        final response = await _api.get('/bookings_enhanced/availability', queryParams: params);
        final data = _api.handleResponse(response);
        // The availability endpoint returns { slots: [...] }
        if (data is Map && data['slots'] is List) {
          // Filter to show only available slots (is_available: true)
          final allSlots = (data['slots'] as List).cast<dynamic>();
          return allSlots.where((slot) {
            final isAvailable = slot['is_available'] ?? true;
            final availableCount = slot['available_count'] ?? 1;
            return isAvailable && availableCount > 0;
          }).toList();
        }
        // Fallback to regular slots endpoint
      } catch (e) {
        print('Error using availability endpoint, falling back to slots: $e');
      }
    }
    
    // Fallback to regular slots endpoint
    final response = await _api.get('/bookings_enhanced/slots', queryParams: params);
    final data = _api.handleResponse(response);
    if (data is List) return (data as List).cast<dynamic>();
    if (data is Map && data['data'] is List) return (data['data'] as List).cast<dynamic>();
    if (data is Map && data['slots'] is List) return (data['slots'] as List).cast<dynamic>();
    return <dynamic>[];
  }
}

// Classes API
class ClassesApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getAll({Map<String, String>? params}) async {
    // Backend: GET /crossfit_studio/classes
    final response = await _api.get('/crossfit_studio/classes', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<Map<String, dynamic>> getById(String id) async {
    // Backend: GET /crossfit_studio/classes/{class_id}
    final response = await _api.get('/crossfit_studio/classes/$id');
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> data) async {
    // Backend: POST /crossfit_studio/classes
    final response = await _api.post('/crossfit_studio/classes', body: data);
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

  Future<Map<String, dynamic>> getById(String id) async {
    final response = await _api.get('/payments/$id');
    return _api.handleResponse(response);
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

  Future<void> delete(String id) async {
    await _api.delete('/enquiries/$id');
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
    // Backend: POST /nutrition/plan
    final response = await _api.post('/nutrition/plan', body: data);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> update(String id, Map<String, dynamic> data) async {
    // Backend: PATCH /nutrition/plan/{plan_id}
    final response = await _api.patch('/nutrition/plan/$id', body: data);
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
    // Backend: GET /operations/monthly_sales
    final response = await _api.get('/operations/monthly_sales', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<List<dynamic>> getExpenses({Map<String, String>? params}) async {
    final response = await _api.get('/accountant/expenses', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<List<dynamic>> getPTSlotSheet({Map<String, String>? params}) async {
    final response = await _api.get('/accountant/pt-slot-sheet', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<Map<String, dynamic>> createPTSlot(Map<String, dynamic> data) async {
    final response = await _api.post('/accountant/pt-slot-sheet', body: data);
    return _api.handleResponse(response);
  }

  Future<List<dynamic>> getSalesTracking({Map<String, String>? params}) async {
    // Backend: GET /operations/sales
    final response = await _api.get('/operations/sales', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<Map<String, dynamic>> getDepartmentSalesReport({Map<String, String>? params}) async {
    // Backend: GET /operations/department_sales_report
    final response = await _api.get('/operations/department_sales_report', queryParams: params);
    return _api.handleResponse(response);
  }

  Future<List<dynamic>> getGymExpenses({Map<String, String>? params}) async {
    final response = await _api.get('/accountant/gym-expenses', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<Map<String, dynamic>> createGymExpense(Map<String, dynamic> data) async {
    final response = await _api.post('/accountant/gym-expenses', body: data);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> getSalarySheet({Map<String, String>? params}) async {
    final response = await _api.get('/accountant/salary_sheet', queryParams: params);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> getMonthlySalesSheet({Map<String, String>? params}) async {
    final response = await _api.get('/accountant/monthly_sales_sheet', queryParams: params);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> getAnnualSalesSheet({Map<String, String>? params}) async {
    final response = await _api.get('/accountant/annual_sales_sheet', queryParams: params);
    return _api.handleResponse(response);
  }

  Future<List<dynamic>> getGymStock({Map<String, String>? params}) async {
    final response = await _api.get('/accountant/gym_stock', queryParams: params);
    final data = _api.handleResponse(response);
    if (data is List) {
      return (data as List).cast<dynamic>();
    }
    if (data is Map) {
      final listData = data['data'];
      if (listData is List) {
        return (listData as List).cast<dynamic>();
      }
    }
    return <dynamic>[];
  }

  Future<Map<String, dynamic>> createGymStock(Map<String, dynamic> data) async {
    final response = await _api.post('/accountant/gym_stock', body: data);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> updateGymStock(String stockId, Map<String, dynamic> data) async {
    final response = await _api.patch('/accountant/gym_stock/$stockId', body: data);
    return _api.handleResponse(response);
  }

  Future<void> deleteGymStock(String stockId) async {
    // Backend does not expose this; keep as no-op
  }

  Future<List<dynamic>> getAppointmentLetters({Map<String, String>? params}) async {
    final response = await _api.get('/accountant/appointments', queryParams: params);
    final data = _api.handleResponse(response);
    if (data is List) {
      return (data as List).cast<dynamic>();
    }
    if (data is Map) {
      final listData = data['data'];
      if (listData is List) {
        return (listData as List).cast<dynamic>();
      }
    }
    return <dynamic>[];
  }

  Future<Map<String, dynamic>> createAppointmentLetter(Map<String, dynamic> data) async {
    final response = await _api.post('/accountant/appointments', body: data);
    return _api.handleResponse(response);
  }

  Future<List<dynamic>> getLeaves({Map<String, String>? params}) async {
    final response = await _api.get('/accountant/leaves', queryParams: params);
    final data = _api.handleResponse(response);
    if (data is List) {
      return (data as List).cast<dynamic>();
    }
    if (data is Map) {
      final listData = data['data'];
      if (listData is List) {
        return (listData as List).cast<dynamic>();
      }
    }
    return <dynamic>[];
  }

  Future<Map<String, dynamic>> getLeaveStats() async {
    final response = await _api.get('/accountant/leaves/stats');
    return _api.handleResponse(response);
  }

  Future<List<dynamic>> getGymChecklist({Map<String, String>? params}) async {
    final response = await _api.get('/accountant/gym_checklist', queryParams: params);
    final data = _api.handleResponse(response);
    if (data is List) {
      return (data as List).cast<dynamic>();
    }
    if (data is Map) {
      final listData = data['data'];
      if (listData is List) {
        return (listData as List).cast<dynamic>();
      }
    }
    return <dynamic>[];
  }

  Future<Map<String, dynamic>> createGymChecklist(Map<String, dynamic> data) async {
    final response = await _api.post('/accountant/gym_checklist', body: data);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> updateGymChecklist(String checklistId, Map<String, dynamic> data) async {
    // Backend does not expose PATCH for gym_checklist.
    return <String, dynamic>{'ok': true};
  }

  Future<void> deleteGymChecklist(String checklistId) async {
    // Backend does not expose this; keep as no-op
  }

  Future<Map<String, dynamic>> getReports({Map<String, String>? params}) async {
    final response = await _api.get('/accountant/reports', queryParams: params);
    return _api.handleResponse(response);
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

  Future<List<dynamic>> getAttendance({Map<String, String>? params}) async {
    final response = await _api.get('/attendance', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<List<dynamic>> getBookings({Map<String, String>? params}) async {
    final response = await _api.get('/bookings', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<Map<String, dynamic>> createBooking(Map<String, dynamic> data) async {
    final response = await _api.post('/bookings', body: data);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> getOverallSalesStats({Map<String, String>? params}) async {
    final response = await _api.get('/front_desk/sales/overall_stats', queryParams: params);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> getTopPerformers({Map<String, String>? params}) async {
    final response = await _api.get('/front_desk/sales/top_performers', queryParams: params);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> getLocationSalesStats({Map<String, String>? params}) async {
    final response = await _api.get('/front_desk/sales/location_stats', queryParams: params);
    return _api.handleResponse(response);
  }

  Future<List<dynamic>> getServiceCalls({Map<String, String>? params}) async {
    final response = await _api.get('/front_desk/service_calls', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<Map<String, dynamic>> createServiceCall(Map<String, dynamic> data) async {
    final response = await _api.post('/front_desk/service_calls', body: data);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> updateServiceCall(String serviceCallId, Map<String, dynamic> data) async {
    // Backend does not support PATCH for service_calls; keep as no-op.
    return <String, dynamic>{'ok': true};
  }

  Future<void> deleteServiceCall(String serviceCallId) async {
    // Backend does not support DELETE for service_calls; keep as no-op.
  }

  Future<List<dynamic>> getCallAssignments({Map<String, String>? params}) async {
    final response = await _api.get('/front_desk/call_assignments', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<Map<String, dynamic>> createCallAssignment(Map<String, dynamic> data) async {
    final response = await _api.post('/front_desk/call_assignments', body: data);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> updateCallAssignment(String assignmentId, Map<String, dynamic> data) async {
    final response = await _api.patch('/front_desk/call_assignments/$assignmentId', body: data);
    return _api.handleResponse(response);
  }

  Future<void> deleteCallAssignment(String assignmentId) async {
    // Backend does not support DELETE for call_assignments; keep as no-op.
  }

  Future<List<dynamic>> getFollowUps({Map<String, String>? params}) async {
    final response = await _api.get('/front_desk/enquiry/followup_due', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<Map<String, dynamic>> createFollowUp(Map<String, dynamic> data) async {
    // Backend expects query params: enquiry_id, notes
    final enquiryId = (data['enquiry_id'] ?? data['enquiryId'] ?? '').toString();
    final notes = (data['notes'] ?? '').toString();
    final response = await _api.post(
      '/front_desk/enquiry/followup_call',
      queryParams: {'enquiry_id': enquiryId, 'notes': notes},
    );
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> updateFollowUp(String followUpId, Map<String, dynamic> data) async {
    // Backend does not support update for followup_call; keep as no-op.
    return <String, dynamic>{'ok': true};
  }

  Future<void> deleteFollowUp(String followUpId) async {
    // Backend does not support delete for followup_call; keep as no-op.
  }

  Future<List<dynamic>> getWorkoutCards({Map<String, String>? params}) async {
    final response = await _api.get('/front_desk/workout_cards', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<Map<String, dynamic>> getWorkoutCardById(String id) async {
    // Backend does not provide GET /workout_cards/{id}. Fetch list and filter client-side.
    final response = await _api.get('/front_desk/workout_cards');
    final data = _api.handleResponse(response);
    final list = data is List ? data : (data is Map && data['data'] is List ? data['data'] : []);
    final found = list.firstWhere(
      (e) => (e is Map) && (e['id']?.toString() == id),
      orElse: () => <String, dynamic>{},
    );
    return found is Map<String, dynamic> ? found : <String, dynamic>{};
  }

  Future<Map<String, dynamic>> getMyPerformanceStats({Map<String, String>? params}) async {
    // Backend: GET /front_desk/performance/my_stats
    final response = await _api.get('/front_desk/performance/my_stats', queryParams: params);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> getMyTargets({Map<String, String>? params}) async {
    // Backend: GET /front_desk/performance/targets
    final response = await _api.get('/front_desk/performance/targets', queryParams: params);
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

  Future<List<dynamic>> getBCReports({Map<String, String>? params}) async {
    final response = await _api.get('/nutrition/reports/bc_reports', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<List<dynamic>> getSupplements({Map<String, String>? params}) async {
    final response = await _api.get('/nutrition/supplements/stock', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<Map<String, dynamic>> createSupplement(Map<String, dynamic> data) async {
    final response = await _api.post('/nutrition/supplements/stock', body: data);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> updateSupplement(String supplementId, Map<String, dynamic> data) async {
    final response = await _api.patch('/nutrition/supplements/stock/$supplementId', body: data);
    return _api.handleResponse(response);
  }

  Future<void> deleteSupplement(String supplementId) async {
    // Backend does not support DELETE for supplement stock; use PATCH instead.
    await _api.patch('/nutrition/supplements/stock/$supplementId', body: {'is_active': false});
  }

  Future<Map<String, dynamic>> assignPendingMember(String memberId, {String? nutritionistId}) async {
    final data = {'member_id': memberId};
    if (nutritionistId != null) {
      data['nutritionist_id'] = nutritionistId;
    }
    final response = await _api.post('/nutrition/member_assignments', body: data);
    return _api.handleResponse(response);
  }

  Future<List<dynamic>> getMemberAssignments({Map<String, String>? params}) async {
    final response = await _api.get('/nutrition/member_assignments', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<List<dynamic>> getBCCounselling({Map<String, String>? params}) async {
    final response = await _api.get('/nutrition/bc_counselling', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<Map<String, dynamic>> createBCCounselling(Map<String, dynamic> data) async {
    final response = await _api.post('/nutrition/bc_counselling', body: data);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> updateBCCounselling(String counsellingId, Map<String, dynamic> data) async {
    final response = await _api.patch('/nutrition/bc_counselling/$counsellingId', body: data);
    return _api.handleResponse(response);
  }

  Future<List<dynamic>> getNextBCAppointments({Map<String, String>? params}) async {
    final response = await _api.get('/nutrition/bc_appointments/next', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<List<dynamic>> getBirthdayAnniversaryCalls({Map<String, String>? params}) async {
    final response = await _api.get('/nutrition/birthday_anniversary_calls', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<Map<String, dynamic>> recordBirthdayAnniversaryCall(Map<String, dynamic> data) async {
    final response = await _api.post('/nutrition/birthday_anniversary_calls', body: data);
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

  Future<List<dynamic>> getPTSlots() async {
    final response = await _api.get('/trainer/pt_slots');
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<Map<String, dynamic>> createPTSlot(Map<String, dynamic> data) async {
    final response = await _api.post('/trainer/pt_slots', body: data);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> updatePTSlot(String slotId, Map<String, dynamic> data) async {
    final response = await _api.patch('/trainer/pt_slots/$slotId', body: data);
    return _api.handleResponse(response);
  }

  Future<void> deletePTSlot(String slotId) async {
    // Backend does not expose DELETE for PT slots.
  }

  Future<List<dynamic>> getTrainingPlans({Map<String, String>? params}) async {
    // Backend does not expose training_plans endpoints.
    return <dynamic>[];
  }

  Future<Map<String, dynamic>> createTrainingPlan(Map<String, dynamic> data) async {
    // Backend does not expose training_plans endpoints.
    return <String, dynamic>{'ok': true, 'id': 'temp-${DateTime.now().millisecondsSinceEpoch}'};
  }

  Future<Map<String, dynamic>> updateTrainingPlan(String planId, Map<String, dynamic> data) async {
    // Backend does not expose training_plans endpoints.
    return <String, dynamic>{'ok': true};
  }

  Future<void> deleteTrainingPlan(String planId) async {
    // Backend does not expose training_plans endpoints.
  }

  Future<Map<String, dynamic>> getMemberMedicalInfo(String memberId) async {
    final response = await _api.get('/members/$memberId');
    final data = _api.handleResponse(response);
    return data is Map ? data : {};
  }
}

// PT Manager API
class PTManagerApi {
  final ApiService _api = ApiService();

  Future<Map<String, dynamic>> getProfile() async {
    final response = await _api.get('/pt_manager/profile');
    final data = _api.handleResponse(response);
    return data is Map ? data : {};
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    final response = await _api.patch('/pt_manager/profile', body: data);
    return _api.handleResponse(response);
  }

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

  Future<List<dynamic>> getLeaveApprovals({Map<String, String>? params}) async {
    // PT Manager leave approvals are handled by /pt_manager router
    final response = await _api.get('/pt_manager/leave_applications/pending', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<Map<String, dynamic>> approveLeave(String leaveId, Map<String, dynamic> data) async {
    // Backend: PATCH /pt_manager/leave_applications/{leave_id}/approve
    final response = await _api.patch('/pt_manager/leave_applications/$leaveId/approve', body: data);
    return _api.handleResponse(response);
  }

  Future<List<dynamic>> getRenewalTargets({Map<String, String>? params}) async {
    // Backend does not currently implement renewal targets under /pt_manager.
    // Return empty list to avoid 404 breaking the app.
    return [];
  }

  Future<List<dynamic>> getTrainers() async {
    // Use staff listing filtered by role=trainer (backend: GET /staff?role=trainer)
    final response = await _api.get('/staff', queryParams: {'role': 'trainer'});
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<Map<String, dynamic>> createRenewalTarget(Map<String, dynamic> data) async {
    // Backend does not currently implement renewal targets under /pt_manager.
    return {'ok': true, 'id': 'temp-${DateTime.now().millisecondsSinceEpoch}'};
  }

  Future<Map<String, dynamic>> updateRenewalTarget(String targetId, Map<String, dynamic> data) async {
    // Backend does not currently implement renewal targets under /pt_manager.
    return {'ok': true};
  }
}

// Maintenance API
class MaintenanceApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getVendors() async {
    // Backend does not expose /maintenance/* endpoints.
    return <dynamic>[];
  }

  Future<List<dynamic>> getReports() async {
    // Backend does not expose /maintenance/* endpoints.
    return <dynamic>[];
  }

  Future<List<dynamic>> getChecklists() async {
    // Backend does not expose /maintenance/* endpoints.
    return <dynamic>[];
  }

  Future<Map<String, dynamic>> createChecklist(Map<String, dynamic> data) async {
    // Backend does not expose /maintenance/* endpoints.
    return <String, dynamic>{'ok': true, 'id': 'temp-${DateTime.now().millisecondsSinceEpoch}'};
  }
}

// Cafe API
class CafeApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getMenu({Map<String, String>? params}) async {
    final response = await _api.get('/cafe/menu', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<Map<String, dynamic>> createMenuItem(Map<String, dynamic> data) async {
    final response = await _api.post('/cafe/menu', body: data);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> updateMenuItem(String id, Map<String, dynamic> data) async {
    final response = await _api.patch('/cafe/menu/$id', body: data);
    return _api.handleResponse(response);
  }

  Future<void> deleteMenuItem(String id) async {
    await _api.delete('/cafe/menu/$id');
  }

  Future<List<dynamic>> getOrders({Map<String, String>? params}) async {
    final response = await _api.get('/cafe/orders', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<List<dynamic>> getStock({Map<String, String>? params}) async {
    final response = await _api.get('/cafe/stock', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<Map<String, dynamic>> createStock(Map<String, dynamic> data) async {
    final response = await _api.post('/cafe/stock', body: data);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> updateStock(String stockId, Map<String, dynamic> data) async {
    final response = await _api.patch('/cafe/stock/$stockId', body: data);
    return _api.handleResponse(response);
  }

  Future<void> deleteStock(String stockId) async {
    await _api.delete('/cafe/stock/$stockId');
  }

  Future<Map<String, dynamic>> getStockReports({Map<String, String>? params}) async {
    final response = await _api.get('/cafe/stock/reports', queryParams: params);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> data) async {
    final response = await _api.post('/cafe/orders', body: data);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> updateOrder(String id, Map<String, dynamic> data) async {
    final response = await _api.patch('/cafe/orders/$id', body: data);
    return _api.handleResponse(response);
  }

  Future<List<dynamic>> getMemberNutritionPlans({Map<String, String>? params}) async {
    final response = await _api.get('/cafe/member-nutrition-plans', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<Map<String, dynamic>> assignNutritionPlan(Map<String, dynamic> data) async {
    final response = await _api.post('/cafe/member-nutrition-plans/assign', body: data);
    return _api.handleResponse(response);
  }

  Future<List<dynamic>> getBirthdayAnniversaryCalls({Map<String, String>? params}) async {
    final response = await _api.get('/cafe/birthday-anniversary-calls', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<Map<String, dynamic>> recordBirthdayAnniversaryCall(Map<String, dynamic> data) async {
    final response = await _api.post('/cafe/birthday-anniversary-calls', body: data);
    return _api.handleResponse(response);
  }

  Future<List<dynamic>> getFollowups({Map<String, String>? params}) async {
    final response = await _api.get('/cafe/followups', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<Map<String, dynamic>> createFollowup(Map<String, dynamic> data) async {
    final response = await _api.post('/cafe/followups', body: data);
    return _api.handleResponse(response);
  }
}

// HRM API
class HRMApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getSalary() async {
    // HRM router is disabled in backend.
    return <dynamic>[];
  }

  Future<List<dynamic>> getOfferLetters() async {
    return <dynamic>[];
  }

  Future<List<dynamic>> getAppointmentLetters() async {
    return <dynamic>[];
  }

  Future<List<dynamic>> getNotices() async {
    return <dynamic>[];
  }

  Future<List<dynamic>> getPromotions() async {
    return <dynamic>[];
  }

  Future<List<dynamic>> getWarningLetters() async {
    return <dynamic>[];
  }

  Future<List<dynamic>> getTerminationLetters() async {
    return <dynamic>[];
  }

  Future<List<dynamic>> getStaffOnboarding() async {
    return <dynamic>[];
  }

  Future<Map<String, dynamic>> createNotice(Map<String, dynamic> data) async {
    return <String, dynamic>{'ok': true, 'id': 'temp-${DateTime.now().millisecondsSinceEpoch}'};
  }

  Future<Map<String, dynamic>> createWarningLetter(Map<String, dynamic> data) async {
    return <String, dynamic>{'ok': true, 'id': 'temp-${DateTime.now().millisecondsSinceEpoch}'};
  }

  Future<Map<String, dynamic>> createTerminationLetter(Map<String, dynamic> data) async {
    return <String, dynamic>{'ok': true, 'id': 'temp-${DateTime.now().millisecondsSinceEpoch}'};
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

  Future<List<dynamic>> getDailyFollowUps({Map<String, String>? params}) async {
    final response = await _api.get('/back_office/daily_followup', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<List<dynamic>> getDailyFollowupReport() async {
    return getDailyFollowUps();
  }


  Future<List<dynamic>> getReports({Map<String, String>? params}) async {
    // Backend does not expose /back_office/reports
    return <dynamic>[];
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

  Future<List<dynamic>> getTrainers({Map<String, String>? params}) async {
    final queryParams = <String, String>{'role': 'trainer'};
    if (params != null) queryParams.addAll(params);
    final response = await _api.get('/staff', queryParams: queryParams);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<List<dynamic>> getPTTargets({Map<String, String>? params}) async {
    final response = await _api.get('/pt-manager/pt_targets', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<List<dynamic>> getWorkoutCards({Map<String, String>? params}) async {
    final response = await _api.get('/front_desk/workout_cards', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }
}

// Housekeeping API
class HousekeepingApi {
  final ApiService _api = ApiService();

  Future<Map<String, dynamic>> getStats() async {
    // Backend does not expose housekeeping endpoints.
    return <String, dynamic>{};
  }

  Future<List<dynamic>> getReports() async {
    // Backend does not expose housekeeping endpoints.
    return <dynamic>[];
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
    // Backend does not expose assistant-manager reports.
    return <dynamic>[];
  }
}

// Operations API
class OperationsApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getReports() async {
    // Backend does not expose /operations/reports.
    return <dynamic>[];
  }

  Future<Map<String, dynamic>> getMonthlySales({Map<String, String>? params}) async {
    final response = await _api.get('/operations/monthly_sales', queryParams: params);
    return _api.handleResponse(response);
  }

  Future<List<dynamic>> getSalesTracking({Map<String, String>? params}) async {
    // Backend: GET /operations/sales
    final response = await _api.get('/operations/sales', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<List<dynamic>> getFrontOfficePerformance({Map<String, String>? params}) async {
    // Backend: GET /front_desk/performance/all_users
    final response = await _api.get('/front_desk/performance/all_users', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<List<dynamic>> getBackOfficePerformance({Map<String, String>? params}) async {
    // Backend: GET /operations/back_office/performance
    final response = await _api.get('/operations/back_office/performance', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<List<dynamic>> getFrontOfficeTargets({Map<String, String>? params}) async {
    // Backend: GET /front_desk/performance/targets
    final response = await _api.get('/front_desk/performance/targets', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<List<dynamic>> getBackOfficeTargets({Map<String, String>? params}) async {
    // Backend: GET /operations/back_office/targets
    final response = await _api.get('/operations/back_office/targets', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<List<dynamic>> getMerchandising({Map<String, String>? params}) async {
    // Backend: use /merchandise/products as merchandising list
    final response = await _api.get('/merchandise/products', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<List<dynamic>> getMerchandiseItems({Map<String, String>? params}) async {
    final response = await _api.get('/operations/merchandise/items', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<Map<String, dynamic>> createMerchandiseItem(Map<String, dynamic> data) async {
    final response = await _api.post('/operations/merchandise/items', body: data);
    return _api.handleResponse(response);
  }

  Future<List<dynamic>> getMerchandiseSales({Map<String, String>? params}) async {
    final response = await _api.get('/operations/merchandise/sales', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<Map<String, dynamic>> createMerchandiseSale(Map<String, dynamic> data) async {
    final response = await _api.post('/operations/merchandise/sales', body: data);
    return _api.handleResponse(response);
  }

  Future<List<dynamic>> getSales({Map<String, String>? params}) async {
    final response = await _api.get('/operations/sales', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<Map<String, dynamic>> createSale(Map<String, dynamic> data) async {
    final response = await _api.post('/operations/sales', body: data);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> getDepartmentSalesReport({Map<String, String>? params}) async {
    final response = await _api.get('/operations/department_sales_report', queryParams: params);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> createBackOfficeTarget(Map<String, dynamic> data) async {
    final response = await _api.post('/operations/back_office/targets', body: data);
    return _api.handleResponse(response);
  }


  Future<List<dynamic>> getStaff({Map<String, String>? params}) async {
    final response = await _api.get('/staff', queryParams: params);
    final data = _api.handleResponse(response);
    if (data is List) {
      return (data as List).cast<dynamic>();
    }
    if (data is Map) {
      final listData = data['data'];
      if (listData is List) {
        return (listData as List).cast<dynamic>();
      }
    }
    return <dynamic>[];
  }

  Future<Map<String, dynamic>> createFrontOfficeTarget(Map<String, dynamic> data) async {
    // Backend uses front_desk targets endpoint for front office
    final response = await _api.post('/front_desk/performance/targets', body: data);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> updateFrontOfficeTarget(String targetId, Map<String, dynamic> data) async {
    // Backend uses POST (create_or_update) for front_desk targets; no PATCH by id.
    final response = await _api.post('/front_desk/performance/targets', body: data);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> updateBackOfficeTarget(String targetId, Map<String, dynamic> data) async {
    // Backend uses POST (create_or_update) for back_office targets; no PATCH by id.
    final response = await _api.post('/operations/back_office/targets', body: data);
    return _api.handleResponse(response);
  }
}

// Dashboard API
class DashboardApi {
  final ApiService _api = ApiService();

  Future<Map<String, dynamic>> getStats({Map<String, String>? params}) async {
    final response = await _api.get('/dashboard/stats', queryParams: params);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> getAttendanceTrends({int days = 7}) async {
    final response = await _api.get('/dashboard/attendance-trends', queryParams: {'days': days.toString()});
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> getSuperadminOverview() async {
    final response = await _api.get('/dashboard/superadmin-overview');
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> getFrontdeskOverview() async {
    final response = await _api.get('/dashboard/frontdesk-overview');
    return _api.handleResponse(response);
  }
}

// Analytics API
class AnalyticsApi {
  final ApiService _api = ApiService();

  Future<Map<String, dynamic>> getDashboard({Map<String, String>? params}) async {
    final response = await _api.get('/analytics/dashboard', queryParams: params);
    return _api.handleResponse(response);
  }

  Future<List<dynamic>> getMetrics({Map<String, String>? params}) async {
    final response = await _api.get('/analytics/metrics', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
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
    final today = DateTime.now();
    final yyyyMmDd = '${today.year.toString().padLeft(4, '0')}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final response = await _api.get(
      '/crossfit_studio/classes',
      queryParams: {'date_from': yyyyMmDd, 'date_to': yyyyMmDd},
    );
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
    // Backend does not expose POST /crossfit_studio/bookings.
    return <String, dynamic>{'ok': true};
  }

  Future<List<dynamic>> getInstructors() async {
    final response = await _api.get('/crossfit_studio/instructors');
    final data = _api.handleResponse(response);
    return data['data'] ?? data;
  }

  Future<List<dynamic>> getEquipmentMaintenance({Map<String, String>? params}) async {
    // Backend does not expose equipment maintenance endpoints under crossfit_studio.
    return <dynamic>[];
  }

  Future<Map<String, dynamic>> createMaintenanceRequest(Map<String, dynamic> data) async {
    // Backend does not expose equipment maintenance endpoints under crossfit_studio.
    return <String, dynamic>{'ok': true};
  }
}

// Locations API
class LocationsApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getAll({Map<String, String>? params}) async {
    final response = await _api.get('/locations', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<Map<String, dynamic>> getById(String id) async {
    final response = await _api.get('/locations/$id');
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> data) async {
    final response = await _api.post('/locations', body: data);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> update(String id, Map<String, dynamic> data) async {
    final response = await _api.patch('/locations/$id', body: data);
    return _api.handleResponse(response);
  }

  Future<void> delete(String id) async {
    await _api.delete('/locations/$id');
  }
}

// Membership Plans API
class MembershipPlansApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getAll({Map<String, String>? params}) async {
    // Backend: GET /registrations/plans
    final response = await _api.get('/registrations/plans', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<Map<String, dynamic>> getById(String id) async {
    final list = await getAll();
    final found = list.firstWhere(
      (p) => (p is Map) && (p['id']?.toString() == id),
      orElse: () => <String, dynamic>{},
    );
    return found is Map<String, dynamic> ? found : <String, dynamic>{};
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> data) async {
    // Backend does not expose membership plan CRUD.
    return <String, dynamic>{'ok': true, 'id': 'temp-${DateTime.now().millisecondsSinceEpoch}'};
  }

  Future<Map<String, dynamic>> update(String id, Map<String, dynamic> data) async {
    // Backend does not expose membership plan CRUD.
    return <String, dynamic>{'ok': true};
  }

  Future<void> delete(String id) async {
    // Backend does not expose membership plan CRUD.
  }
}

// Equipment API
class EquipmentApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getAll({Map<String, String>? params}) async {
    // Backend does not currently expose an /equipment router.
    return <dynamic>[];
  }

  Future<Map<String, dynamic>> getById(String id) async {
    return <String, dynamic>{};
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> data) async {
    return <String, dynamic>{'ok': true, 'id': 'temp-${DateTime.now().millisecondsSinceEpoch}'};
  }

  Future<Map<String, dynamic>> update(String id, Map<String, dynamic> data) async {
    return <String, dynamic>{'ok': true};
  }

  Future<void> delete(String id) async {
    // no-op
  }
}


// Announcements API
class AnnouncementsApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getAll({Map<String, String>? params}) async {
    final response = await _api.get('/announcements', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> data) async {
    final response = await _api.post('/announcements', body: data);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> update(String id, Map<String, dynamic> data) async {
    final response = await _api.patch('/announcements/$id', body: data);
    return _api.handleResponse(response);
  }

  Future<void> delete(String id) async {
    await _api.delete('/announcements/$id');
  }

  Future<Map<String, dynamic>> send(String id) async {
    final response = await _api.post('/announcements/$id/send');
    return _api.handleResponse(response);
  }
}

// Settings API
class SettingsApi {
  final ApiService _api = ApiService();

  Future<Map<String, dynamic>> get() async {
    final response = await _api.get('/settings');
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> update(Map<String, dynamic> data) async {
    final response = await _api.patch('/settings', body: data);
    return _api.handleResponse(response);
  }
}

// Freeze API (Membership Freeze Management)
class FreezeApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getAll({Map<String, String>? params}) async {
    final response = await _api.get('/freezes', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<Map<String, dynamic>> getById(String id) async {
    final response = await _api.get('/freezes/$id');
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> data) async {
    final response = await _api.post('/freezes', body: data);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> update(String id, Map<String, dynamic> data) async {
    final response = await _api.put('/freezes/$id', body: data);
    return _api.handleResponse(response);
  }

  Future<void> delete(String id) async {
    await _api.delete('/freezes/$id');
  }

  Future<Map<String, dynamic>> approve(String id) async {
    final response = await _api.patch('/freezes/$id/approve');
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> reject(String id, {String? reason}) async {
    final response = await _api.patch('/freezes/$id/reject', body: reason != null ? {'reason': reason} : null);
    return _api.handleResponse(response);
  }
}

// Nutrition Plans API (Admin Management)
class NutritionPlansApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getAll({Map<String, String>? params}) async {
    final response = await _api.get('/nutrition/plans', queryParams: params);
    final data = _api.handleResponse(response);
    return data['data'] ?? (data is List ? data : []);
  }

  Future<Map<String, dynamic>> getById(String id) async {
    final response = await _api.get('/nutrition/plan/$id');
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> data) async {
    final response = await _api.post('/nutrition/plan', body: data);
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> update(String id, Map<String, dynamic> data) async {
    final response = await _api.patch('/nutrition/plan/$id', body: data);
    return _api.handleResponse(response);
  }

  Future<void> delete(String id) async {
    await _api.delete('/nutrition/plan/$id');
  }

  Future<Map<String, dynamic>> approve(String id) async {
    final response = await _api.post('/nutrition/plan/$id/approve');
    return _api.handleResponse(response);
  }
}

// InBody API
class InbodyApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getAll({Map<String, String>? params}) async {
    // Backend does not expose InBody endpoints.
    return <dynamic>[];
  }

  Future<Map<String, dynamic>> getById(String id) async {
    // Backend does not expose InBody endpoints.
    return <String, dynamic>{};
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
final dashboardApi = DashboardApi();
final locationsApi = LocationsApi();
final membershipPlansApi = MembershipPlansApi();
final equipmentApi = EquipmentApi();
final announcementsApi = AnnouncementsApi();
final settingsApi = SettingsApi();
final freezeApi = FreezeApi();
final nutritionPlansApi = NutritionPlansApi();
// Notifications API
class NotificationsApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getAll({Map<String, String>? params}) async {
    final response = await _api.get('/notifications', queryParams: params);
    final data = _api.handleResponse(response);
    if (data is List) {
      return (data as List).cast<dynamic>();
    }
    if (data is Map) {
      final listData = data['data'];
      if (listData is List) {
        return (listData as List).cast<dynamic>();
      }
    }
    return <dynamic>[];
  }

  Future<Map<String, dynamic>> markAsRead(String id) async {
    final response = await _api.patch('/notifications/$id/read', body: {});
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> markAllAsRead() async {
    // Backend: POST /notifications/read-all
    final response = await _api.post('/notifications/read-all');
    return _api.handleResponse(response);
  }

  Future<Map<String, dynamic>> clearAll() async {
    final response = await _api.delete('/notifications/clear-all');
    return _api.handleResponse(response);
  }
}

// Merchandise API
class MerchandiseApi {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getProducts({Map<String, String>? params}) async {
    final response = await _api.get('/merchandise/products', queryParams: params);
    final data = _api.handleResponse(response);
    if (data is List) {
      return (data as List).cast<dynamic>();
    }
    if (data is Map) {
      final listData = data['data'];
      if (listData is List) {
        return (listData as List).cast<dynamic>();
      }
    }
    return <dynamic>[];
  }

  Future<Map<String, dynamic>> getProductById(String id) async {
    // Backend does not expose GET /merchandise/products/{id}. Fetch list and filter client-side.
    final products = await getProducts();
    final found = products.firstWhere(
      (p) => (p is Map) && (p['id']?.toString() == id),
      orElse: () => <String, dynamic>{},
    );
    return found is Map<String, dynamic> ? found : <String, dynamic>{};
  }
}

final inbodyApi = InbodyApi();
final notificationsApi = NotificationsApi();
final merchandiseApi = MerchandiseApi();

