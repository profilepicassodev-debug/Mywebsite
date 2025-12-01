import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class DailyFollowUp {
  final String id;
  final String memberId;
  final String memberName;
  final String phone;
  final String followUpType;
  final DateTime followUpDate;
  final String status;
  final String notes;
  final String assignedTo;

  DailyFollowUp copyWith({
    String? id,
    String? memberId,
    String? memberName,
    String? phone,
    String? followUpType,
    DateTime? followUpDate,
    String? status,
    String? notes,
    String? assignedTo,
  }) {
    return DailyFollowUp(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      memberName: memberName ?? this.memberName,
      phone: phone ?? this.phone,
      followUpType: followUpType ?? this.followUpType,
      followUpDate: followUpDate ?? this.followUpDate,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      assignedTo: assignedTo ?? this.assignedTo,
    );
  }

  DailyFollowUp({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.phone,
    required this.followUpType,
    required this.followUpDate,
    this.status = 'Pending',
    this.notes = '',
    required this.assignedTo,
  });
}

class DailyFollowUpsPage extends StatefulWidget {
  const DailyFollowUpsPage({Key? key}) : super(key: key);

  @override
  _DailyFollowUpsPageState createState() => _DailyFollowUpsPageState();
}

class _DailyFollowUpsPageState extends State<DailyFollowUpsPage> {
  final List<DailyFollowUp> _followUps = <DailyFollowUp>[
    DailyFollowUp(
      id: '1',
      memberId: 'M001',
      memberName: 'John Doe',
      phone: '+1234567890',
      followUpType: 'Membership Renewal',
      followUpDate: DateTime.now().add(const Duration(days: 2)),
      status: 'Pending',
      notes: 'Interested in annual plan',
      assignedTo: 'Sarah Johnson',
    ),
    // Add more sample data as needed
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _searchController = TextEditingController();
  String _filterStatus = 'All';
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final filteredFollowUps = _followUps.where((followUp) {
      final matchesSearch = followUp.memberName
              .toLowerCase()
              .contains(_searchController.text.toLowerCase()) ||
          followUp.phone.contains(_searchController.text) ||
          followUp.memberId.contains(_searchController.text);
      final matchesStatus =
          _filterStatus == 'All' || followUp.status == _filterStatus;
      final matchesDate = followUp.followUpDate.year == _selectedDate.year &&
          followUp.followUpDate.month == _selectedDate.month &&
          followUp.followUpDate.day == _selectedDate.day;

      return matchesSearch && matchesStatus && matchesDate;
    }).toList();

    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Daily Follow-ups',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.pureBlack,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddFollowUpDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(
            child: ListView.builder(
              itemCount: filteredFollowUps.length,
              itemBuilder: (context, index) {
                final followUp = filteredFollowUps[index];
                return _buildFollowUpCard(followUp);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddFollowUpDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFilterBar() {
    return Card(
      margin: const EdgeInsets.all(8.0),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Search',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _filterStatus,
                    items: ['All', 'Pending', 'Completed', 'Rescheduled']
                        .map((status) => DropdownMenuItem(
                              value: status,
                              child: Text(status),
                            ))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _filterStatus = value!;
                      });
                    },
                    decoration: const InputDecoration(
                      labelText: 'Status',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextButton.icon(
                    onPressed: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime(2023),
                        lastDate: DateTime(2025),
                      );
                      if (date != null) {
                        setState(() {
                          _selectedDate = date;
                        });
                      }
                    },
                    icon: const Icon(Icons.calendar_today),
                    label: Text(
                      DateFormat('MMM dd, yyyy').format(_selectedDate),
                    ),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                        side: BorderSide(color: Colors.grey[400]!), // Add border
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFollowUpCard(DailyFollowUp followUp) {
    // Create a local copy of followUp to avoid modifying the original
    final DailyFollowUp followUpCopy = followUp;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: _getStatusColor(followUp.status),
          child: Text(
            followUp.memberName[0],
            style: const TextStyle(color: Colors.white),
          ),
        ),
        title: Text(
          followUp.memberName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${followUp.followUpType} • ${DateFormat('MMM dd, hh:mm a').format(followUp.followUpDate)}',
        ),
        trailing: Chip(
          label: Text(
            followUp.status,
            style: TextStyle(
              color: _getStatusTextColor(followUp.status),
            ),
          ),
          backgroundColor: _getStatusColor(followUp.status).withOpacity(0.2),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow('Member ID', followUp.memberId),
                _buildInfoRow('Phone', followUp.phone),
                _buildInfoRow('Assigned To', followUp.assignedTo),
                const SizedBox(height: 8),
                const Text(
                  'Notes:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(followUp.notes),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => _showEditFollowUpDialog(followUp),
                      child: const Text('EDIT'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        // Mark as completed action
setState(() {
                          // In a real app, update the status in the database
                          final index = _followUps.indexWhere((f) => f.id == followUp.id);
                          if (index != -1) {
                            _followUps[index] = followUp.copyWith(status: 'Completed');
                          }
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Follow-up marked as completed'),
                          ),
                        );
                      },
                      child: const Text('MARK COMPLETED'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const Text(': '),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rescheduled':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  Color _getStatusTextColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green[800]!;
      case 'pending':
        return Colors.orange[800]!;
      case 'rescheduled':
        return Colors.blue[800]!;
      default:
        return Colors.grey[800]!;
    }
  }

  void _showAddFollowUpDialog() {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) => _FollowUpForm(
        onSave: (DailyFollowUp followUp) {
          setState(() {
            _followUps.add(followUp);
          });
          Navigator.pop(context);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Follow-up added successfully')),
            );
          }
        },
      ),
    );
  }

  void _showEditFollowUpDialog(DailyFollowUp followUp) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) => _FollowUpForm(
        followUp: followUp,
        onSave: (DailyFollowUp updatedFollowUp) {
          setState(() {
            final int index = _followUps.indexWhere((f) => f.id == updatedFollowUp.id);
            if (index != -1) {
              _followUps[index] = updatedFollowUp;
            }
          });
          Navigator.pop(context);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Follow-up updated successfully')),
            );
          }
        },
      ),
    );
  }
}

class _FollowUpForm extends StatefulWidget {
  final DailyFollowUp? followUp;
  final Function(DailyFollowUp) onSave;

  const _FollowUpForm({
    Key? key,
    this.followUp,
    required this.onSave,
  }) : super(key: key);

  @override
  __FollowUpFormState createState() => __FollowUpFormState();
}

class __FollowUpFormState extends State<_FollowUpForm> {
  final _formKey = GlobalKey<FormState>();
  late String _memberName;
  late String _memberId;
  late String _phone;
  late String _followUpType;
  late DateTime _followUpDate;
  late String _status;
  late String _notes;
  late String _assignedTo;

  final List<String> _followUpTypes = <String>[
    'Membership Renewal',
    'Payment Follow-up',
    'Trial Follow-up',
    'General Follow-up',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _memberName = widget.followUp?.memberName ?? '';
    _memberId = widget.followUp?.memberId ?? '';
    _phone = widget.followUp?.phone ?? '';
    _followUpType = widget.followUp?.followUpType ?? _followUpTypes.first;
    _followUpDate = widget.followUp?.followUpDate ?? DateTime.now();
    _status = widget.followUp?.status ?? 'Pending';
    _notes = widget.followUp?.notes ?? '';
    _assignedTo = widget.followUp?.assignedTo ?? 'Current User'; // In a real app, get current user
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.followUp == null ? 'Add Follow-up' : 'Edit Follow-up'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: _memberName,
                decoration: const InputDecoration(labelText: 'Member Name'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter member name';
                  }
                  return null;
                },
                onSaved: (value) => _memberName = value!,
              ),
              TextFormField(
                initialValue: _memberId,
                decoration: const InputDecoration(labelText: 'Member ID'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter member ID';
                  }
                  return null;
                },
                onSaved: (value) => _memberId = value!,
              ),
              TextFormField(
                initialValue: _phone,
                decoration: const InputDecoration(labelText: 'Phone'),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter phone number';
                  }
                  return null;
                },
                onSaved: (value) => _phone = value!,
              ),
              DropdownButtonFormField<String>(
                value: _followUpType,
                decoration: const InputDecoration(labelText: 'Follow-up Type'),
                items: _followUpTypes
                    .map((type) => DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _followUpType = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text('Follow-up Date: '),
                  TextButton(
                    onPressed: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: _followUpDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (date != null) {
                        setState(() {
                          _followUpDate = date;
                        });
                      }
                    },
                    child: Text(DateFormat('MMM dd, yyyy').format(_followUpDate)),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.fromDateTime(_followUpDate),
                      );
                      if (time != null) {
                        setState(() {
                          _followUpDate = DateTime(
                            _followUpDate.year,
                            _followUpDate.month,
                            _followUpDate.day,
                            time.hour,
                            time.minute,
                          );
                        });
                      }
                    },
                    child: Text(DateFormat('hh:mm a').format(_followUpDate)),
                  ),
                ],
              ),
              TextFormField(
                initialValue: _notes,
                decoration: const InputDecoration(labelText: 'Notes'),
                maxLines: 3,
                onSaved: (value) => _notes = value ?? '',
              ),
              if (widget.followUp != null) ...{
                DropdownButtonFormField<String>(
                  value: _status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: ['Pending', 'Completed', 'Rescheduled']
                      .map((status) => DropdownMenuItem(
                            value: status,
                            child: Text(status),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _status = value!;
                    });
                  },
                ),
              },
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('CANCEL'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              _saveForm();
            }
          },
          child: const Text('SAVE'),
        ),
      ],
    );
  }

  void _saveForm() {
    if (_formKey.currentState?.validate() ?? false) {
      _formKey.currentState?.save();
      final DailyFollowUp followUp = DailyFollowUp(
        id: widget.followUp?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        memberId: _memberId,
        memberName: _memberName,
        phone: _phone,
        followUpType: _followUpType,
        followUpDate: _followUpDate,
        status: widget.followUp?.status ?? _status,
        notes: _notes,
        assignedTo: _assignedTo,
      );
      widget.onSave(followUp);
    }
  }
}
