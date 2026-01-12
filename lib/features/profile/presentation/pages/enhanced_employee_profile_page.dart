import 'package:flutter/material.dart';
import '../../data/repositories/employee_repository_impl.dart';
import '../../../../core/network/api_client.dart';
import '../widgets/photo_upload_widget.dart';
import 'employee_documents_page.dart';
import 'employee_appreciation_page.dart';
import 'employee_remarks_page.dart';
import 'leave_application_page.dart';
import 'attendance_summary_page.dart';

class EnhancedEmployeeProfilePage extends StatefulWidget {
  final String employeeId;

  const EnhancedEmployeeProfilePage({
    Key? key,
    required this.employeeId,
  }) : super(key: key);

  @override
  State<EnhancedEmployeeProfilePage> createState() => _EnhancedEmployeeProfilePageState();
}

class _EnhancedEmployeeProfilePageState extends State<EnhancedEmployeeProfilePage> {
  late final EmployeeRepositoryImpl _repository;
  Map<String, dynamic>? _profile;
  Map<String, dynamic>? _stats;
  bool _isLoading = false;
  String? _photoUrl;

  @override
  void initState() {
    super.initState();
    _repository = EmployeeRepositoryImpl(apiClient: ApiClient());
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);

    try {
      final data = await _repository.getEmployeeProfile(widget.employeeId);
      setState(() {
        _profile = data['employee'];
        _stats = data['stats'];
        _photoUrl = _profile?['photo_url'];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading profile: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadProfile,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _profile == null
              ? const Center(child: Text('Profile not found'))
              : RefreshIndicator(
                  onRefresh: _loadProfile,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 24),
                      _buildStats(),
                      const SizedBox(height: 24),
                      _buildQuickActions(),
                      const SizedBox(height: 24),
                      _buildMenuItems(),
                    ],
                  ),
                ),
    );
  }

  Widget _buildHeader() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            PhotoUploadWidget(
              employeeId: widget.employeeId,
              currentPhotoUrl: _photoUrl,
              onPhotoUploaded: (url) {
                setState(() => _photoUrl = url);
              },
            ),
            const SizedBox(height: 16),
            Text(
              _profile!['full_name'] ?? 'Employee',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (_profile!['email'] != null) ...[
              const SizedBox(height: 4),
              Text(
                _profile!['email'],
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
            ],
            if (_profile!['phone'] != null) ...[
              const SizedBox(height: 4),
              Text(
                _profile!['phone'],
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
            ],
            if (_profile!['role'] != null) ...[
              const SizedBox(height: 8),
              Chip(
                label: Text(_profile!['role']),
                backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStats() {
    if (_stats == null) return const SizedBox.shrink();

    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.description,
            label: 'Documents',
            value: _stats!['document_count']?.toString() ?? '0',
            color: Colors.blue,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EmployeeDocumentsPage(employeeId: widget.employeeId),
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            icon: Icons.emoji_events,
            label: 'Awards',
            value: _stats!['appreciation_count']?.toString() ?? '0',
            color: Colors.amber,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EmployeeAppreciationPage(employeeId: widget.employeeId),
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            icon: Icons.calendar_today,
            label: 'Attendance',
            value: _stats!['attendance_days_this_month']?.toString() ?? '0',
            color: Colors.green,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AttendanceSummaryPage(employeeId: widget.employeeId),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Quick Actions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.event_busy),
            title: const Text('Apply for Leave'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => LeaveApplicationPage(employeeId: widget.employeeId),
                ),
              );
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.calendar_today),
            title: const Text('View Attendance'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AttendanceSummaryPage(employeeId: widget.employeeId),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItems() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'More',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        _MenuCard(
          icon: Icons.description,
          title: 'My Documents',
          subtitle: 'View and manage your documents',
          color: Colors.blue,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EmployeeDocumentsPage(employeeId: widget.employeeId),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        _MenuCard(
          icon: Icons.emoji_events,
          title: 'Appreciation & Awards',
          subtitle: 'View your achievements',
          color: Colors.amber,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EmployeeAppreciationPage(employeeId: widget.employeeId),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        _MenuCard(
          icon: Icons.comment,
          title: 'Remarks & Feedback',
          subtitle: 'View feedback and remarks',
          color: Colors.purple,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EmployeeRemarksPage(employeeId: widget.employeeId),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final VoidCallback? onTap;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                label,
                style: const TextStyle(fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _MenuCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
