import 'package:flutter/material.dart';
import '../../data/models/employee_document_model.dart';
import '../../data/repositories/employee_repository_impl.dart';
import '../../../../core/network/api_client.dart';

class EmployeeRemarksPage extends StatefulWidget {
  final String employeeId;

  const EmployeeRemarksPage({
    Key? key,
    required this.employeeId,
  }) : super(key: key);

  @override
  State<EmployeeRemarksPage> createState() => _EmployeeRemarksPageState();
}

class _EmployeeRemarksPageState extends State<EmployeeRemarksPage> {
  late final EmployeeRepositoryImpl _repository;
  List<EmployeeRemarkModel> _remarks = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _repository = EmployeeRepositoryImpl(apiClient: ApiClient());
    _loadRemarks();
  }

  Future<void> _loadRemarks() async {
    setState(() => _isLoading = true);

    try {
      final remarks = await _repository.getRemarks(widget.employeeId);
      setState(() {
        _remarks = remarks;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading remarks: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Remarks & Feedback'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _remarks.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _loadRemarks,
                  child: _buildRemarksList(),
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.comment_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No remarks yet',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildRemarksList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _remarks.length,
      itemBuilder: (context, index) {
        final remark = _remarks[index];
        return _RemarkCard(remark: remark);
      },
    );
  }
}

class _RemarkCard extends StatelessWidget {
  final EmployeeRemarkModel remark;

  const _RemarkCard({required this.remark});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildTypeChip(),
                const Spacer(),
                if (remark.severity != null) _buildSeverityChip(),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              remark.remark,
              style: const TextStyle(fontSize: 14),
            ),
            if (remark.actionRequired == true && remark.actionTaken != true) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.warning, size: 16, color: Colors.orange),
                    SizedBox(width: 8),
                    Text(
                      'Action Required',
                      style: TextStyle(color: Colors.orange, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
            if (remark.actionTaken == true && remark.actionNotes != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.check_circle, size: 16, color: Colors.green),
                        SizedBox(width: 8),
                        Text(
                          'Action Taken',
                          style: TextStyle(color: Colors.green, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      remark.actionNotes!,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTypeChip() {
    Color color;
    IconData icon;

    switch (remark.remarkType) {
      case 'positive':
        color = Colors.green;
        icon = Icons.thumb_up;
        break;
      case 'negative':
        color = Colors.red;
        icon = Icons.thumb_down;
        break;
      case 'warning':
        color = Colors.orange;
        icon = Icons.warning;
        break;
      case 'feedback':
        color = Colors.blue;
        icon = Icons.feedback;
        break;
      default:
        color = Colors.grey;
        icon = Icons.comment;
    }

    return Chip(
      avatar: Icon(icon, size: 16, color: color),
      label: Text(remark.remarkTypeLabel),
      backgroundColor: color.withOpacity(0.1),
      labelStyle: TextStyle(color: color, fontWeight: FontWeight.w600),
    );
  }

  Widget _buildSeverityChip() {
    Color color;

    switch (remark.severity) {
      case 'critical':
        color = Colors.red;
        break;
      case 'high':
        color = Colors.orange;
        break;
      case 'medium':
        color = Colors.blue;
        break;
      default:
        color = Colors.grey;
    }

    return Chip(
      label: Text(remark.severityLabel),
      backgroundColor: color.withOpacity(0.1),
      labelStyle: TextStyle(color: color, fontSize: 12),
    );
  }
}
