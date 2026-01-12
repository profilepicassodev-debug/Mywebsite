import 'package:flutter/material.dart';
import '../../data/models/stock_model.dart';
import '../../data/repositories/stock_repository_impl.dart';
import '../../../../core/network/api_client.dart';
import 'maintenance_log_page.dart';

class MachineStockPage extends StatefulWidget {
  const MachineStockPage({Key? key}) : super(key: key);

  @override
  State<MachineStockPage> createState() => _MachineStockPageState();
}

class _MachineStockPageState extends State<MachineStockPage> {
  late final StockRepositoryImpl _repository;
  List<MachineStockModel> _machines = [];
  bool _isLoading = false;
  bool _maintenanceDueOnly = false;

  @override
  void initState() {
    super.initState();
    _repository = StockRepositoryImpl(apiClient: ApiClient());
    _loadMachines();
  }

  Future<void> _loadMachines() async {
    setState(() => _isLoading = true);

    try {
      final machines = await _repository.getMachineStock(
        maintenanceDue: _maintenanceDueOnly,
      );
      setState(() {
        _machines = machines;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading machines: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Machines & Equipment'),
        actions: [
          Switch(
            value: _maintenanceDueOnly,
            onChanged: (value) {
              setState(() => _maintenanceDueOnly = value);
              _loadMachines();
            },
          ),
          const Padding(
            padding: EdgeInsets.only(right: 8),
            child: Center(child: Text('Maintenance Due')),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadMachines,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _machines.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _loadMachines,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _machines.length,
                    itemBuilder: (context, index) {
                      return _MachineCard(
                        machine: _machines[index],
                        repository: _repository,
                      );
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
          Icon(Icons.build_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No machines found',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}

class _MachineCard extends StatelessWidget {
  final MachineStockModel machine;
  final StockRepositoryImpl repository;

  const _MachineCard({
    required this.machine,
    required this.repository,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MaintenanceLogPage(machineId: machine.id),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          machine.equipmentName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (machine.brand != null || machine.model != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            '${machine.brand ?? ''} ${machine.model ?? ''}'.trim(),
                            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                          ),
                        ],
                      ],
                    ),
                  ),
                  _buildConditionChip(),
                ],
              ),
              if (machine.assignedTo != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      machine.assignedTo!,
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ],
              if (machine.nextMaintenanceDate != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.build_circle,
                      size: 16,
                      color: machine.needsMaintenance ? Colors.orange : Colors.blue,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Next Maintenance: ${_formatDate(machine.nextMaintenanceDate!)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: machine.needsMaintenance ? Colors.orange : Colors.blue,
                        fontWeight: machine.needsMaintenance ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MaintenanceLogPage(machineId: machine.id),
                        ),
                      );
                    },
                    icon: const Icon(Icons.history),
                    label: const Text('View History'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConditionChip() {
    Color color;
    String label;

    switch (machine.condition) {
      case 'excellent':
        color = Colors.green;
        label = 'Excellent';
        break;
      case 'good':
        color = Colors.blue;
        label = 'Good';
        break;
      case 'fair':
        color = Colors.orange;
        label = 'Fair';
        break;
      case 'poor':
        color = Colors.red;
        label = 'Poor';
        break;
      case 'needs_repair':
        color = Colors.red;
        label = 'Repair';
        break;
      default:
        color = Colors.grey;
        label = machine.condition;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
