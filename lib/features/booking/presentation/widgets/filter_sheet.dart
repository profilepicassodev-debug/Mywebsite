import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:thexl_gym/features/booking/presentation/providers/booking_provider.dart';

class FilterSheet extends StatefulWidget {
  const FilterSheet({Key? key}) : super(key: key);

  @override
  _FilterSheetState createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late String? _selectedInstructor;
  late String? _selectedDifficulty;
  late String? _selectedRoom;

  @override
  void initState() {
    super.initState();
    final provider = context.read<BookingProvider>();
    _selectedInstructor = provider.selectedInstructor;
    _selectedDifficulty = provider.selectedDifficulty;
    _selectedRoom = provider.selectedRoom;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BookingProvider>();
    
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filter Classes',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          
          const Divider(),
          const SizedBox(height: 8),
          
          // Instructor Filter
          _buildSectionTitle('Instructor'),
          _buildChips(
            items: provider.availableInstructors,
            selectedItem: _selectedInstructor,
            onSelected: (value) {
              setState(() {
                _selectedInstructor = value == _selectedInstructor ? null : value;
              });
            },
          ),
          
          const SizedBox(height: 16),
          
          // Difficulty Filter
          _buildSectionTitle('Difficulty Level'),
          _buildChips(
            items: provider.availableDifficulties,
            selectedItem: _selectedDifficulty,
            onSelected: (value) {
              setState(() {
                _selectedDifficulty = value == _selectedDifficulty ? null : value;
              });
            },
          ),
          
          const SizedBox(height: 16),
          
          // Room Filter
          _buildSectionTitle('Room'),
          _buildChips(
            items: provider.availableRooms,
            selectedItem: _selectedRoom,
            onSelected: (value) {
              setState(() {
                _selectedRoom = value == _selectedRoom ? null : value;
              });
            },
          ),
          
          const SizedBox(height: 24),
          
          // Action Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _selectedInstructor = null;
                      _selectedDifficulty = null;
                      _selectedRoom = null;
                    });
                    provider.clearFilters();
                  },
                  child: const Text('Reset Filters'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    provider.setFilters(
                      instructor: _selectedInstructor,
                      difficulty: _selectedDifficulty,
                      room: _selectedRoom,
                    );
                    Navigator.pop(context);
                  },
                  child: const Text('Apply Filters'),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
        ],
      ),
    );
  }
  
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }
  
  Widget _buildChips({
    required List<String> items,
    required String? selectedItem,
    required Function(String) onSelected,
  }) {
    if (items.isEmpty) {
      return const Text('No options available');
    }
    
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items.map((item) {
        final isSelected = item == selectedItem;
        return FilterChip(
          label: Text(item),
          selected: isSelected,
          onSelected: (_) => onSelected(item),
          backgroundColor: Colors.grey[200],
          selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
          checkmarkColor: Theme.of(context).primaryColor,
          labelStyle: TextStyle(
            color: isSelected ? Theme.of(context).primaryColor : Colors.black87,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        );
      }).toList(),
    );
  }
}
