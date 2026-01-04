import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/routing/app_routes.dart';

class RegistrationsPage extends StatefulWidget {
  const RegistrationsPage({super.key});

  @override
  State<RegistrationsPage> createState() => _RegistrationsPageState();
}

class _RegistrationsPageState extends State<RegistrationsPage> {
  List<Map<String, dynamic>> _registrations = [];
  List<Map<String, dynamic>> _filteredRegistrations = [];
  bool _loading = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchRegistrations();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchRegistrations() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching registrations...');
      // Registrations are actually members - fetch from members API
      final response = await api.membersApi.getAll(params: {'limit': '10000', 'page': '1'});
      print('✅ Registrations response: ${response.runtimeType}');
      
      List<Map<String, dynamic>> registrationsList = [];
      if (response is List) {
        registrationsList = (response as List).map((item) {
          if (item is Map<String, dynamic>) {
            return item;
          }
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      } else if (response is Map) {
        final listData = response['data'];
        if (listData is List) {
          registrationsList = (listData as List).map((item) {
            if (item is Map<String, dynamic>) {
              return item;
            }
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }
      
      print('✅ Parsed ${registrationsList.length} registrations');
      setState(() {
        _registrations = registrationsList;
        _filteredRegistrations = registrationsList;
      });
    } catch (e) {
      print('❌ Error fetching registrations: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to fetch registrations. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      if (mounted) {
        setState(() {
          _registrations = [];
          _filteredRegistrations = [];
        });
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredRegistrations = _registrations;
      } else {
        _filteredRegistrations = _registrations.where((registration) {
          final name = (registration['name'] ?? '').toString().toLowerCase();
          final email = (registration['email'] ?? '').toString().toLowerCase();
          final phone = (registration['phone'] ?? '').toString().toLowerCase();
          final status = (registration['status'] ?? '').toString().toLowerCase();
          final searchLower = query.toLowerCase();
          return name.contains(searchLower) || email.contains(searchLower) || phone.contains(searchLower) || status.contains(searchLower);
        }).toList();
      }
    });
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return NeonTheme.neonGreen;
      case 'rejected':
        return NeonTheme.warning;
      case 'pending':
        return NeonTheme.neonOrange;
      default:
        return NeonTheme.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text('Registrations', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.add_rounded, color: Colors.white),
            onPressed: () {
              Get.toNamed(AppRoutes.adminMembers);
            },
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonBlue))
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(NeonTheme.spacingLG),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: TextField(
                      controller: _searchController,
                      style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                      decoration: InputDecoration(
                        hintText: 'Search registrations...',
                        hintStyle: TextStyle(color: NeonTheme.textSecondary),
                        prefixIcon: Icon(Icons.search_rounded, color: NeonTheme.textSecondary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.95),
                      ),
                      onChanged: _onSearchChanged,
                    ),
                  ),
                ),
                Expanded(
                  child: _filteredRegistrations.isEmpty
                      ? Center(
                          child: Container(
                            padding: EdgeInsets.all(NeonTheme.spacing4XL),
                            decoration: BoxDecoration(
                              color: NeonTheme.bgCard,
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.person_add_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                                SizedBox(height: NeonTheme.spacingLG),
                                Text(
                                  'No registrations found',
                                  style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600, color: NeonTheme.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchRegistrations,
                          color: NeonTheme.neonBlue,
                          child: ListView.builder(
                            itemCount: _filteredRegistrations.length,
                            padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG),
                            itemBuilder: (context, index) {
                              return _buildRegistrationCard(_filteredRegistrations[index]);
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildRegistrationCard(Map<String, dynamic> registration) {
    final name = registration['name'] ?? 'Unknown';
    final status = (registration['status'] ?? 'pending').toString().toLowerCase();
    final statusColor = _getStatusColor(status);
    final email = (registration['email'] ?? '').toString();
    final phone = (registration['phone'] ?? '').toString();
    
    IconData statusIcon = Icons.pending_rounded;
    switch (status) {
      case 'completed':
      case 'approved':
        statusIcon = Icons.check_circle_rounded;
        break;
      case 'rejected':
      case 'cancelled':
        statusIcon = Icons.close_rounded;
        break;
      default:
        statusIcon = Icons.pending_rounded;
    }

    String subtitle = '';
    if (email.isNotEmpty) {
      subtitle = email;
    } else if (phone.isNotEmpty) {
      subtitle = phone;
    }

    return Padding(
      padding: EdgeInsets.only(bottom: NeonTheme.spacingMD),
      child: PremiumListCard(
        title: name,
        subtitle: subtitle,
        trailing: status.toUpperCase(),
        leadingIcon: statusIcon,
        accentColor: statusColor,
        onTap: () {
          Get.snackbar('Info', 'Registration details coming soon');
        },
        padding: EdgeInsets.all(NeonTheme.spacingLG),
      ),
    );
  }
}
