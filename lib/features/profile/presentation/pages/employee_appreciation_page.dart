import 'package:flutter/material.dart';
import '../../data/models/employee_document_model.dart';
import '../../data/repositories/employee_repository_impl.dart';
import '../../../../core/network/api_client.dart';

class EmployeeAppreciationPage extends StatefulWidget {
  final String employeeId;

  const EmployeeAppreciationPage({
    Key? key,
    required this.employeeId,
  }) : super(key: key);

  @override
  State<EmployeeAppreciationPage> createState() => _EmployeeAppreciationPageState();
}

class _EmployeeAppreciationPageState extends State<EmployeeAppreciationPage> {
  late final EmployeeRepositoryImpl _repository;
  List<EmployeeAppreciationModel> _appreciations = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _repository = EmployeeRepositoryImpl(apiClient: ApiClient());
    _loadAppreciations();
  }

  Future<void> _loadAppreciations() async {
    setState(() => _isLoading = true);

    try {
      final appreciations = await _repository.getAppreciation(widget.employeeId);
      setState(() {
        _appreciations = appreciations;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading appreciations: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Appreciation & Awards'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _appreciations.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _loadAppreciations,
                  child: _buildAppreciationsList(),
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.emoji_events_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No appreciation yet',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Keep up the great work!',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildAppreciationsList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _appreciations.length,
      itemBuilder: (context, index) {
        final appreciation = _appreciations[index];
        return _AppreciationCard(appreciation: appreciation);
      },
    );
  }
}

class _AppreciationCard extends StatelessWidget {
  final EmployeeAppreciationModel appreciation;

  const _AppreciationCard({required this.appreciation});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildIcon(),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appreciation.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        appreciation.appreciationTypeLabel,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  appreciation.timeAgo,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
            if (appreciation.description != null) ...[
              const SizedBox(height: 12),
              Text(
                appreciation.description!,
                style: const TextStyle(fontSize: 14),
              ),
            ],
            if (appreciation.amount != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.currency_rupee, size: 16, color: Colors.green),
                    Text(
                      appreciation.amount!.toStringAsFixed(0),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (appreciation.certificateUrl != null) ...[
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () {
                  // TODO: Open certificate
                },
                icon: const Icon(Icons.file_download),
                label: const Text('View Certificate'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildIcon() {
    IconData icon;
    Color color;

    switch (appreciation.appreciationType) {
      case 'award':
        icon = Icons.emoji_events;
        color = Colors.amber;
        break;
      case 'recognition':
        icon = Icons.star;
        color = Colors.orange;
        break;
      case 'bonus':
      case 'performance_bonus':
        icon = Icons.attach_money;
        color = Colors.green;
        break;
      case 'certificate':
        icon = Icons.card_membership;
        color = Colors.blue;
        break;
      case 'employee_of_month':
        icon = Icons.workspace_premium;
        color = Colors.purple;
        break;
      default:
        icon = Icons.thumb_up;
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 32),
    );
  }
}
