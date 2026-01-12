import 'package:flutter/material.dart';

class StockQuantityAdjuster extends StatefulWidget {
  final int currentQuantity;
  final Function(int) onAdjust;

  const StockQuantityAdjuster({
    Key? key,
    required this.currentQuantity,
    required this.onAdjust,
  }) : super(key: key);

  @override
  State<StockQuantityAdjuster> createState() => _StockQuantityAdjusterState();
}

class _StockQuantityAdjusterState extends State<StockQuantityAdjuster> {
  final TextEditingController _controller = TextEditingController();
  bool _isAdjusting = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showAdjustDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Adjust Stock Quantity'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Current Quantity: ${widget.currentQuantity}'),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Quantity Change',
                hintText: 'Enter positive to add, negative to subtract',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              _controller.clear();
              Navigator.pop(context);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final change = int.tryParse(_controller.text);
              if (change == null || change == 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter a valid quantity change')),
                );
                return;
              }

              if (widget.currentQuantity + change < 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Insufficient stock')),
                );
                return;
              }

              setState(() => _isAdjusting = true);
              Navigator.pop(context);
              await widget.onAdjust(change);
              setState(() => _isAdjusting = false);
              _controller.clear();
            },
            child: const Text('Adjust'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _isAdjusting ? null : _showAdjustDialog,
            icon: _isAdjusting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.edit),
            label: const Text('Adjust Quantity'),
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          icon: const Icon(Icons.add),
          onPressed: _isAdjusting
              ? null
              : () async {
                  setState(() => _isAdjusting = true);
                  await widget.onAdjust(1);
                  setState(() => _isAdjusting = false);
                },
          tooltip: 'Add 1',
        ),
        IconButton(
          icon: const Icon(Icons.remove),
          onPressed: _isAdjusting || widget.currentQuantity <= 0
              ? null
              : () async {
                  setState(() => _isAdjusting = true);
                  await widget.onAdjust(-1);
                  setState(() => _isAdjusting = false);
                },
          tooltip: 'Subtract 1',
        ),
      ],
    );
  }
}
