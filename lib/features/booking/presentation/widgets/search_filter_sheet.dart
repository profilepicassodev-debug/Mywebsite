import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:thexl_gym/core/constants/app_colors.dart';
import 'package:thexl_gym/features/booking/presentation/providers/search_provider.dart';

class SearchFilterSheet extends StatefulWidget {
  const SearchFilterSheet({Key? key}) : super(key: key);

  @override
  _SearchFilterSheetState createState() => _SearchFilterSheetState();
}

class _SearchFilterSheetState extends State<SearchFilterSheet> {
  late DateTime? _startDate;
  late DateTime? _endDate;
  late String? _instructor;
  late String? _difficulty;
  late String? _room;
  
  final List<String> _difficultyLevels = [
    'Beginner',
    'Intermediate',
    'Advanced',
    'All Levels'
  ];
  
  // Mock data - in a real app, this would come from an API
  final List<String> _instructors = [
    'Alex Johnson',
    'Maria Garcia',
    'David Kim',
    'Sarah Williams',
    'James Wilson'
  ];
  
  final List<String> _rooms = [
    'Yoga Studio',
    'Main Hall',
    'Cycling Room',
    'HIIT Zone',
    'Pilates Studio'
  ];

  @override
  void initState() {
    super.initState();
    final provider = context.read<SearchProvider>();
    _startDate = provider.startDate;
    _endDate = provider.endDate;
    _instructor = provider.instructor;
    _difficulty = provider.difficulty;
    _room = provider.room;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(),
          const SizedBox(height: 16),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildDateRangePicker(),
                  const SizedBox(height: 24),
                  _buildSection(
                    title: 'Instructor',
                    selectedValue: _instructor,
                    items: _instructors,
                    onSelected: (value) => setState(() => _instructor = value),
                  ),
                  const SizedBox(height: 16),
                  _buildSection(
                    title: 'Difficulty Level',
                    selectedValue: _difficulty,
                    items: _difficultyLevels,
                    onSelected: (value) => setState(() => _difficulty = value),
                  ),
                  const SizedBox(height: 16),
                  _buildSection(
                    title: 'Room',
                    selectedValue: _room,
                    items: _rooms,
                    onSelected: (value) => setState(() => _room = value),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Filter Results',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        TextButton(
          onPressed: _clearAllFilters,
          child: const Text('Clear All'),
        ),
      ],
    );
  }

  Widget _buildDateRangePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Date Range',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildDateButton(
                label: 'Start Date',
                date: _startDate,
                onPressed: () => _selectDate(isStartDate: true),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildDateButton(
                label: 'End Date',
                date: _endDate,
                onPressed: () => _selectDate(isStartDate: false),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDateButton({
    required String label,
    required DateTime? date,
    required VoidCallback onPressed,
  }) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.calendar_today,
            size: 16,
            color: Theme.of(context).primaryColor,
          ),
          const SizedBox(width: 8),
          Text(
            date != null ? _formatDate(date) : label,
            style: TextStyle(
              color: date != null ? Colors.black87 : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required String? selectedValue,
    required List<String> items,
    required Function(String?) onSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: items.map((item) {
            final isSelected = selectedValue == item;
            return FilterChip(
              label: Text(item),
              selected: isSelected,
              onSelected: (selected) {
                onSelected(selected ? item : null);
              },
              backgroundColor: Colors.grey[200],
              selectedColor: AppColors.primary.withOpacity(0.2),
              checkmarkColor: AppColors.primary,
              labelStyle: TextStyle(
                color: isSelected ? AppColors.primary : Colors.black87,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Cancel'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: _applyFilters,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Apply Filters'),
          ),
        ),
      ],
    );
  }

  Future<void> _selectDate({required bool isStartDate}) async {
    final initialDate = isStartDate ? _startDate : _endDate;
    final firstDate = isStartDate
        ? DateTime.now()
        : _startDate ?? DateTime.now();
    final lastDate = DateTime.now().add(const Duration(days: 365));

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate ?? firstDate,
      firstDate: firstDate,
      lastDate: lastDate,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedDate != null) {
      setState(() {
        if (isStartDate) {
          _startDate = selectedDate;
          // If end date is before start date, update it
          if (_endDate != null && _endDate!.isBefore(selectedDate)) {
            _endDate = null;
          }
        } else {
          _endDate = selectedDate;
        }
      });
    }
  }

  void _clearAllFilters() {
    setState(() {
      _startDate = null;
      _endDate = null;
      _instructor = null;
      _difficulty = null;
      _room = null;
    });
  }

  void _applyFilters() {
    Navigator.pop(context, {
      'startDate': _startDate,
      'endDate': _endDate,
      'instructor': _instructor,
      'difficulty': _difficulty,
      'room': _room,
    });
  }

  String _formatDate(DateTime date) {
    return DateFormat('MMM d, yyyy').format(date);
  }
}
