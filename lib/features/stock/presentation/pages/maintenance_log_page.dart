import 'package:flutter/material.dart';
import '../../data/models/stock_model.dart';
import '../../data/repositories/stock_repository_impl.dart';
import '../../../../core/network/api_client.dart';
import '../widgets/maintenance_form.dart';

class MaintenanceLogPage extends StatefulWidget {
  final String machineId;

  const MaintenanceLogPage({
    Key? key,
    required this.machineId,
  }) : super(key: key);

  @override
  State<MaintenanceLogPage> createState() => _MaintenanceLogPageState();
}

class _MaintenanceLogPageState extends State<MaintenanceLogPage> {
  late final StockRepositoryImpl _repository;
  List<MaintenanceLogModel> _logs = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _repository = StockRepositoryImpl(apiClient: ApiClient());
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    setState(() => _isLoading = true);

    try {
      final logs = await _repository.getMaintenanceLog(widget.machineId);
      setState(() {
        _logs = logs;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading logs: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Maintenance History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => MaintenanceForm(
                  machineId: widget.machineId,
                  repository: _repository,
                  onSubmitted: () {
                    Navigator.pop(context);
                    _loadLogs();
                  },
                ),
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _logs.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _loadLogs,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _logs.length,
                    itemBuilder: (context, index) {
                      return _LogCard(log: _logs[index]);
                    },
                  ),
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No maintenance records',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => MaintenanceForm(
                  machineId: widget.machineId,
                  repository: _repository,
                  onSubmitted: () {
                    Navigator.pop(context);
                    _loadLogs();
                  },
                ),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Add Maintenance Record'),
          ),
        ],
      ),
    );
  }
}

class _LogCard extends StatelessWidget {
  final MaintenanceLogModel log;

  const _LogCard({required this.log});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildTypeChip(),
                const Spacer(),
                Text(
                  _formatDate(log.performedAt),
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
            if (log.description != null) ...[
              const SizedBox(height: 8),
              Text(log.description!),
            ],
            if (log.cost != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.currency_rupee, size: 16, color: Colors.green),
                  Text(
                    'Cost: ₹${log.cost!.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ],
            if (log.partsReplaced != null) ...[
              const SizedBox(height: 8),
              Text(
                'Parts Replaced: ${log.partsReplaced}',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
            if (log.nextMaintenanceDate != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 16, color: Colors.blue),
                  const SizedBox(width: 4),
                  Text(
                    'Next: ${_formatDate(log.nextMaintenanceDate!)}',
                    style: const TextStyle(fontSize: 12, color: Colors.blue),
                  ),
                ],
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

    switch (log.maintenanceType) {
      case 'routine':
        color = Colors.blue;
        icon = Icons.build;
        break;
      case 'repair':
        color = Colors.red;
        icon = Icons.warning;
        break;
      case 'inspection':
        color = Colors.orange;
        icon = Icons.search;
        break;
      case 'emergency':
        color = Colors.red;
        icon = Icons.error;
        break;
      default:
        color = Colors.grey;
        icon = Icons.build;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            log.maintenanceType.toUpperCase(),
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
