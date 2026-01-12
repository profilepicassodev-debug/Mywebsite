import 'package:flutter/material.dart';
import '../../data/models/stock_model.dart';
import '../../data/repositories/stock_repository_impl.dart';
import '../../../../core/network/api_client.dart';
import '../widgets/stock_quantity_adjuster.dart';

class NutricareStockPage extends StatefulWidget {
  const NutricareStockPage({Key? key}) : super(key: key);

  @override
  State<NutricareStockPage> createState() => _NutricareStockPageState();
}

class _NutricareStockPageState extends State<NutricareStockPage> {
  late final StockRepositoryImpl _repository;
  List<NutricareStockModel> _stock = [];
  bool _isLoading = false;
  bool _lowStockOnly = false;

  @override
  void initState() {
    super.initState();
    _repository = StockRepositoryImpl(apiClient: ApiClient());
    _loadStock();
  }

  Future<void> _loadStock() async {
    setState(() => _isLoading = true);

    try {
      final stock = await _repository.getNutricareStock(lowStockOnly: _lowStockOnly);
      setState(() {
        _stock = stock;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading stock: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nutricare Stock'),
        actions: [
          Switch(
            value: _lowStockOnly,
            onChanged: (value) {
              setState(() => _lowStockOnly = value);
              _loadStock();
            },
          ),
          const Padding(
            padding: EdgeInsets.only(right: 8),
            child: Center(child: Text('Low Stock')),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadStock,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _stock.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _loadStock,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _stock.length,
                    itemBuilder: (context, index) {
                      return _StockCard(
                        stock: _stock[index],
                        repository: _repository,
                        onUpdated: _loadStock,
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
          Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No stock items',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}

class _StockCard extends StatelessWidget {
  final NutricareStockModel stock;
  final StockRepositoryImpl repository;
  final VoidCallback onUpdated;

  const _StockCard({
    required this.stock,
    required this.repository,
    required this.onUpdated,
  });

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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stock.itemName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (stock.itemCode != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Code: ${stock.itemCode}',
                          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        ),
                      ],
                    ],
                  ),
                ),
                _buildStatusChip(),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _InfoItem(
                    label: 'Current',
                    value: '${stock.currentQuantity} ${stock.unit}',
                  ),
                ),
                Expanded(
                  child: _InfoItem(
                    label: 'Minimum',
                    value: '${stock.minimumQuantity} ${stock.unit}',
                  ),
                ),
                if (stock.unitPrice != null)
                  Expanded(
                    child: _InfoItem(
                      label: 'Price',
                      value: '₹${stock.unitPrice!.toStringAsFixed(2)}',
                    ),
                  ),
              ],
            ),
            if (stock.expiryDate != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 16, color: Colors.orange),
                  const SizedBox(width: 4),
                  Text(
                    'Expires: ${_formatDate(stock.expiryDate!)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: stock.expiryDate!.isBefore(DateTime.now().add(const Duration(days: 30)))
                          ? Colors.red
                          : Colors.orange,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            StockQuantityAdjuster(
              currentQuantity: stock.currentQuantity,
              onAdjust: (change) async {
                try {
                  await repository.updateNutricareStock(
                    stockId: stock.id,
                    quantityChange: change,
                  );
                  onUpdated();
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error updating stock: $e')),
                    );
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip() {
    Color color;
    String label;

    switch (stock.stockStatus) {
      case 'Out of Stock':
        color = Colors.red;
        label = 'Out';
        break;
      case 'Low Stock':
        color = Colors.orange;
        label = 'Low';
        break;
      default:
        color = Colors.green;
        label = 'OK';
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

class _InfoItem extends StatelessWidget {
  final String label;
  final String value;

  const _InfoItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
