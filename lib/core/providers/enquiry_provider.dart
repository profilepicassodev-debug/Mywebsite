import 'package:flutter/foundation.dart';
import '../models/enquiry_model.dart';

class EnquiryProvider extends ChangeNotifier {
  List<EnquiryModel> _enquiries = [];
  List<String> _counselors = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String _statusFilter = 'all';
  String _counselorFilter = 'all';

  List<EnquiryModel> get enquiries => _enquiries;
  List<String> get counselors => _counselors;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String get statusFilter => _statusFilter;
  String get counselorFilter => _counselorFilter;

  List<EnquiryModel> get filteredEnquiries {
    List<EnquiryModel> filtered = _enquiries;

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((enquiry) =>
          enquiry.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          enquiry.email.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          enquiry.phone.contains(_searchQuery)).toList();
    }

    // Apply status filter
    if (_statusFilter != 'all') {
      filtered = filtered.where((enquiry) => enquiry.status == _statusFilter).toList();
    }

    // Apply counselor filter
    if (_counselorFilter != 'all') {
      filtered = filtered.where((enquiry) => enquiry.assignedCounselorId == _counselorFilter).toList();
    }

    return filtered;
  }

  List<EnquiryModel> get pendingEnquiries {
    return _enquiries.where((enquiry) => enquiry.status == 'pending').toList();
  }

  List<EnquiryModel> get overdueEnquiries {
    final now = DateTime.now();
    return _enquiries.where((enquiry) {
      if (enquiry.lastContactDate == null) return false;
      final daysSinceContact = now.difference(enquiry.lastContactDate!).inDays;
      return daysSinceContact > 3 && enquiry.status != 'converted';
    }).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setStatusFilter(String status) {
    _statusFilter = status;
    notifyListeners();
  }

  void setCounselorFilter(String counselorId) {
    _counselorFilter = counselorId;
    notifyListeners();
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  Future<void> loadEnquiries() async {
    setLoading(true);
    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));
    
    _enquiries = [
      EnquiryModel(
        id: '1',
        name: 'John Doe',
        email: 'john@example.com',
        phone: '+1234567890',
        whatsappNumber: '+1234567890',
        enquiryType: 'Membership',
        message: 'Interested in premium membership',
        status: 'pending',
        assignedCounselorId: 'counselor1',
        assignedCounselorName: 'Sarah Wilson',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        isAutoAssigned: true,
        source: 'website',
      ),
      EnquiryModel(
        id: '2',
        name: 'Jane Smith',
        email: 'jane@example.com',
        phone: '+1234567891',
        whatsappNumber: '+1234567891',
        enquiryType: 'Personal Training',
        message: 'Looking for personal training sessions',
        status: 'contacted',
        assignedCounselorId: 'counselor2',
        assignedCounselorName: 'Mike Johnson',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        lastContactDate: DateTime.now().subtract(const Duration(days: 1)),
        isAutoAssigned: false,
        source: 'walk-in',
      ),
      EnquiryModel(
        id: '3',
        name: 'Bob Wilson',
        email: 'bob@example.com',
        phone: '+1234567892',
        whatsappNumber: '+1234567892',
        enquiryType: 'Diet Consultation',
        message: 'Need diet plan consultation',
        status: 'converted',
        assignedCounselorId: 'counselor1',
        assignedCounselorName: 'Sarah Wilson',
        createdAt: DateTime.now().subtract(const Duration(days: 7)),
        lastContactDate: DateTime.now().subtract(const Duration(days: 2)),
        isAutoAssigned: true,
        source: 'referral',
      ),
    ];

    _counselors = [
      'Sarah Wilson',
      'Mike Johnson',
      'Emily Davis',
      'Chris Miller',
    ];

    setLoading(false);
  }

  Future<void> addEnquiry(EnquiryModel enquiry) async {
    _enquiries.add(enquiry);
    notifyListeners();
  }

  Future<void> updateEnquiry(String id, EnquiryModel updatedEnquiry) async {
    final index = _enquiries.indexWhere((enquiry) => enquiry.id == id);
    if (index != -1) {
      _enquiries[index] = updatedEnquiry;
      notifyListeners();
    }
  }

  Future<void> deleteEnquiry(String id) async {
    _enquiries.removeWhere((enquiry) => enquiry.id == id);
    notifyListeners();
  }

  Future<void> assignCounselor(String enquiryId, String counselorId, String counselorName) async {
    final enquiry = _enquiries.firstWhere((e) => e.id == enquiryId);
    final updatedEnquiry = enquiry.copyWith(
      assignedCounselorId: counselorId,
      assignedCounselorName: counselorName,
      isAutoAssigned: false,
    );
    await updateEnquiry(enquiryId, updatedEnquiry);
  }

  Future<void> updateEnquiryStatus(String enquiryId, String status) async {
    final enquiry = _enquiries.firstWhere((e) => e.id == enquiryId);
    final updatedEnquiry = enquiry.copyWith(
      status: status,
      lastContactDate: DateTime.now(),
    );
    await updateEnquiry(enquiryId, updatedEnquiry);
  }

  Future<void> bulkUpdateStatus(List<String> enquiryIds, String status) async {
    for (String id in enquiryIds) {
      await updateEnquiryStatus(id, status);
    }
  }

  Future<void> bulkAssignCounselor(List<String> enquiryIds, String counselorId, String counselorName) async {
    for (String id in enquiryIds) {
      await assignCounselor(id, counselorId, counselorName);
    }
  }

  String generateCSV() {
    final csvData = StringBuffer();
    csvData.writeln('ID,Name,Email,Phone,WhatsApp,Type,Status,Counselor,Created Date,Last Contact');
    
    for (final enquiry in _enquiries) {
      csvData.writeln([
        enquiry.id,
        enquiry.name,
        enquiry.email,
        enquiry.phone,
        enquiry.whatsappNumber,
        enquiry.enquiryType,
        enquiry.status,
        enquiry.assignedCounselorName ?? 'Unassigned',
        enquiry.createdAt.toIso8601String().split('T')[0],
        enquiry.lastContactDate?.toIso8601String().split('T')[0] ?? 'Never',
      ].join(','));
    }
    
    return csvData.toString();
  }
}
