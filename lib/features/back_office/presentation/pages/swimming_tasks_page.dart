import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';

class SwimmingTask {
  final String id;
  final String title;
  final String description;
  final String poolArea;
  final DateTime dueDate;
  final String assignedTo;
  final String status; // 'pending', 'in_progress', 'completed'
  final int priority; // 1 (high) to 3 (low)
  final DateTime? completedAt;

  SwimmingTask({
    required this.id,
    required this.title,
    this.description = '',
    required this.poolArea,
    required this.dueDate,
    required this.assignedTo,
    this.status = 'pending',
    this.priority = 2,
    this.completedAt,
  });

  SwimmingTask copyWith({
    String? id,
    String? title,
    String? description,
    String? poolArea,
    DateTime? dueDate,
    String? assignedTo,
    String? status,
    int? priority,
    DateTime? completedAt,
  }) {
    return SwimmingTask(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      poolArea: poolArea ?? this.poolArea,
      dueDate: dueDate ?? this.dueDate,
      assignedTo: assignedTo ?? this.assignedTo,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}

class SwimmingTasksPage extends StatefulWidget {
  const SwimmingTasksPage({super.key});

  @override
  State<SwimmingTasksPage> createState() => _SwimmingTasksPageState();
}

class _SwimmingTasksPageState extends State<SwimmingTasksPage> {
  final List<SwimmingTask> _tasks = [
    SwimmingTask(
      id: '1',
      title: 'Chlorine Level Check',
      description: 'Check and adjust chlorine levels in the main pool',
      poolArea: 'Main Pool',
      dueDate: DateTime.now().add(const Duration(hours: 2)),
      assignedTo: 'John Smith',
      status: 'pending',
      priority: 1,
    ),
    SwimmingTask(
      id: '2',
      title: 'Clean Pool Deck',
      description: 'Sweep and mop the pool deck area',
      poolArea: 'Outdoor Pool',
      dueDate: DateTime.now().add(const Duration(days: 1)),
      assignedTo: 'Sarah Johnson',
      status: 'in_progress',
      priority: 2,
    ),
    SwimmingTask(
      id: '3',
      title: 'Inspect Safety Equipment',
      description: 'Check all life rings and first aid kits',
      poolArea: 'All Areas',
      dueDate: DateTime.now().subtract(const Duration(hours: 2)),
      assignedTo: 'Mike Wilson',
      status: 'completed',
      priority: 1,
      completedAt: DateTime.now().subtract(const Duration(hours: 1)),
    ),
  ];

  final _formKey = GlobalKey<FormState>();
  final _searchController = TextEditingController();
  String _filterStatus = 'all';
  String _filterPoolArea = 'all';
  int _selectedPriority = 0; // 0 means all priorities

  @override
  Widget build(BuildContext context) {
    final filteredTasks = _tasks.where((task) {
      final matchesSearch = task.title
              .toLowerCase()
              .contains(_searchController.text.toLowerCase()) ||
          task.description.toLowerCase().contains(
                _searchController.text.toLowerCase(),
              ) ||
          task.assignedTo
              .toLowerCase()
              .contains(_searchController.text.toLowerCase());

      final matchesStatus = _filterStatus == 'all' || task.status == _filterStatus;
      final matchesPoolArea =
          _filterPoolArea == 'all' || task.poolArea == _filterPoolArea;
      final matchesPriority = _selectedPriority == 0 || task.priority == _selectedPriority;

      return matchesSearch && matchesStatus && matchesPoolArea && matchesPriority;
    }).toList();

    // Sort tasks by due date (earliest first) and priority (highest first)
    filteredTasks.sort((a, b) {
      if (a.dueDate.isBefore(b.dueDate)) return -1;
      if (a.dueDate.isAfter(b.dueDate)) return 1;
      return a.priority.compareTo(b.priority);
    });

    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Swimming Pool Tasks',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.pureBlack),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: AppTheme.primaryBlue),
            onPressed: _showAddTaskDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(
            child: filteredTasks.isEmpty
                ? Center(
                    child: GlassCard.strong(
                      padding: EdgeInsets.all(40.w),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.pool_outlined, size: 64.sp, color: AppTheme.mediumGray),
                          SizedBox(height: 16.h),
                          Text(
                            'No tasks found',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.darkGray,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.all(16.w),
                    itemCount: filteredTasks.length,
                    itemBuilder: (context, index) {
                      return _buildTaskCard(filteredTasks[index]);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddTaskDialog,
        backgroundColor: AppTheme.primaryBlue,
        icon: Icon(Icons.add, color: AppTheme.pureWhite),
        label: Text(
          'Add Task',
          style: AppTheme.titleMedium.copyWith(
            color: AppTheme.pureWhite,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildFilterBar() {
    return GlassCard.strong(
      margin: EdgeInsets.all(16.w),
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          GlassTextField(
            controller: _searchController,
            hintText: 'Search tasks...',
            prefixIcon: Icons.search,
            onChanged: (_) => setState(() {}),
          ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _filterStatus,
                    items: [
                      const DropdownMenuItem(
                        value: 'all',
                        child: Text('All Statuses'),
                      ),
                      ...['pending', 'in_progress', 'completed'].map((status) {
                        return DropdownMenuItem(
                          value: status,
                          child: Text(
                            status.replaceAll('_', ' ').toUpperCase(),
                          ),
                        );
                      }).toList(),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _filterStatus = value ?? 'all';
                      });
                    },
                    decoration: InputDecoration(
                      labelText: 'Status',
                      labelStyle: AppTheme.bodyMedium.copyWith(color: AppTheme.darkGray),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                        borderSide: BorderSide(color: AppTheme.pureWhite.withValues(alpha: 0.3)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                        borderSide: BorderSide(color: AppTheme.pureWhite.withValues(alpha: 0.3)),
                      ),
                      filled: true,
                      fillColor: AppTheme.pureWhite.withValues(alpha: 0.2),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 0),
                    ),
                    isDense: true,
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _filterPoolArea,
                    items: [
                      const DropdownMenuItem(
                        value: 'all',
                        child: Text('All Areas'),
                      ),
                      ...['Main Pool', 'Outdoor Pool', 'Kids Pool', 'Jacuzzi']
                          .map((area) {
                        return DropdownMenuItem(
                          value: area,
                          child: Text(area),
                        );
                      }).toList(),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _filterPoolArea = value ?? 'all';
                      });
                    },
                    decoration: InputDecoration(
                      labelText: 'Pool Area',
                      labelStyle: AppTheme.bodyMedium.copyWith(color: AppTheme.darkGray),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                        borderSide: BorderSide(color: AppTheme.pureWhite.withValues(alpha: 0.3)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                        borderSide: BorderSide(color: AppTheme.pureWhite.withValues(alpha: 0.3)),
                      ),
                      filled: true,
                      fillColor: AppTheme.pureWhite.withValues(alpha: 0.2),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 0),
                    ),
                    isDense: true,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildPriorityChip(0, 'All', Icons.all_inclusive),
                  SizedBox(width: 8.w),
                  _buildPriorityChip(1, 'High', Icons.priority_high, AppTheme.error),
                  SizedBox(width: 8.w),
                  _buildPriorityChip(2, 'Medium', Icons.low_priority, AppTheme.warning),
                  SizedBox(width: 8.w),
                  _buildPriorityChip(3, 'Low', Icons.arrow_downward, AppTheme.success),
                ],
              ),
            ),
          ],
        ),
    );
  }

  Widget _buildPriorityChip(int priority, String label, IconData icon,
      [Color? color]) {
    final isSelected = _selectedPriority == priority;
    final chipColor = color ?? AppTheme.primaryBlue;
    return GlassBadge(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16.sp, color: isSelected ? AppTheme.pureWhite : chipColor),
          SizedBox(width: 4.w),
          Text(
            label,
            style: AppTheme.bodySmall.copyWith(
              color: isSelected ? AppTheme.pureWhite : AppTheme.darkGray,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
      variant: isSelected
          ? (priority == 1
              ? BadgeVariant.error
              : priority == 2
                  ? BadgeVariant.warning
                  : priority == 3
                      ? BadgeVariant.success
                      : BadgeVariant.primary)
          : BadgeVariant.secondary,
      onTap: () {
        setState(() {
          _selectedPriority = isSelected ? 0 : priority;
        });
      },
    );
  }

  Widget _buildTaskCard(SwimmingTask task) {
    final isCompleted = task.status == 'completed';
    final isOverdue = !isCompleted && task.dueDate.isBefore(DateTime.now());
    
    return GlassCard.strong(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      child: Row(
        children: [
          Checkbox(
            value: isCompleted,
            activeColor: AppTheme.success,
            onChanged: (value) {
              setState(() {
                final index = _tasks.indexWhere((t) => t.id == task.id);
                if (index != -1) {
                  _tasks[index] = task.copyWith(
                    status: value == true ? 'completed' : 'pending',
                    completedAt: value == true ? DateTime.now() : null,
                  );
                }
              });
            },
          ),
          Expanded(
            child: InkWell(
              onTap: () => _showTaskDetails(task),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          task.title,
                          style: AppTheme.titleMedium.copyWith(
                            decoration: isCompleted ? TextDecoration.lineThrough : null,
                            fontWeight: FontWeight.w700,
                            fontSize: 16.sp,
                            color: isCompleted ? AppTheme.mediumGray : AppTheme.pureBlack,
                          ),
                        ),
                      ),
                      _buildPriorityIndicator(task.priority, isCompleted),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  if (task.description.isNotEmpty) ...[
                    Text(
                      task.description,
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.darkGray,
                        fontSize: 12.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                  ],
                  Row(
                    children: [
                      Icon(Icons.place, size: 14.sp, color: AppTheme.mediumGray),
                      SizedBox(width: 4.w),
                      Text(
                        task.poolArea,
                        style: AppTheme.bodySmall.copyWith(
                          fontSize: 12.sp,
                          color: AppTheme.darkGray,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Icon(Icons.person, size: 14.sp, color: AppTheme.mediumGray),
                      SizedBox(width: 4.w),
                      Text(
                        task.assignedTo,
                        style: AppTheme.bodySmall.copyWith(
                          fontSize: 12.sp,
                          color: AppTheme.darkGray,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 14.sp,
                        color: isOverdue ? AppTheme.error : AppTheme.mediumGray,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        DateFormat('MMM d, h:mm a').format(task.dueDate),
                        style: AppTheme.bodySmall.copyWith(
                          fontSize: 12.sp,
                          color: isOverdue ? AppTheme.error : AppTheme.darkGray,
                          fontWeight: isOverdue ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      if (isOverdue) ...[
                        SizedBox(width: 8.w),
                        GlassBadge(
                          label: 'OVERDUE',
                          variant: BadgeVariant.error,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityIndicator(int priority, bool isCompleted) {
    Color color;
    String label;
    
    switch (priority) {
      case 1:
        color = AppTheme.error;
        label = 'H';
        break;
      case 2:
        color = AppTheme.warning;
        label = 'M';
        break;
      case 3:
        color = AppTheme.success;
        label = 'L';
        break;
      default:
        color = AppTheme.mediumGray;
        label = '?';
    }
    
    if (isCompleted) {
      color = AppTheme.mediumGray;
    }
    
    return Container(
      width: 28.w,
      height: 28.w,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2),
      ),
      child: Center(
        child: Text(
          label,
          style: AppTheme.bodySmall.copyWith(
            color: isCompleted ? AppTheme.mediumGray : color,
            fontWeight: FontWeight.bold,
            fontSize: 12.sp,
          ),
        ),
      ),
    );
  }

  void _showAddTaskDialog() {
    showDialog(
      context: context,
      builder: (context) => _TaskForm(
        onSave: (task) {
          setState(() {
            _tasks.add(task);
          });
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Task added successfully')),
          );
        },
      ),
    );
  }

  void _showTaskDetails(SwimmingTask task) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _TaskDetailsSheet(
        task: task,
        onUpdate: (updatedTask) {
          setState(() {
            final index = _tasks.indexWhere((t) => t.id == updatedTask.id);
            if (index != -1) {
              _tasks[index] = updatedTask;
            }
          });
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Task updated')),
          );
        },
        onDelete: () {
          setState(() {
            _tasks.removeWhere((t) => t.id == task.id);
          });
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Task deleted')),
          );
        },
      ),
    );
  }
}

class _TaskForm extends StatefulWidget {
  final Function(SwimmingTask) onSave;
  final SwimmingTask? task;

  const _TaskForm({
    Key? key,
    required this.onSave,
    this.task,
  }) : super(key: key);

  @override
  _TaskFormState createState() => _TaskFormState();
}

class _TaskFormState extends State<_TaskForm> {
  final _formKey = GlobalKey<FormState>();
  late String _title;
  late String _description;
  late String _poolArea;
  late DateTime _dueDate;
  late String _assignedTo;
  late int _priority;

  final List<String> _poolAreas = [
    'Main Pool',
    'Outdoor Pool',
    'Kids Pool',
    'Jacuzzi',
    'All Areas',
  ];

  final List<String> _staffMembers = [
    'John Smith',
    'Sarah Johnson',
    'Mike Wilson',
    'Emily Davis',
    'David Brown',
  ];

  @override
  void initState() {
    super.initState();
    _title = widget.task?.title ?? '';
    _description = widget.task?.description ?? '';
    _poolArea = widget.task?.poolArea ?? _poolAreas.first;
    _dueDate = widget.task?.dueDate ?? DateTime.now().add(const Duration(hours: 1));
    _assignedTo = widget.task?.assignedTo ?? _staffMembers.first;
    _priority = widget.task?.priority ?? 2;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.task == null ? 'Add New Task' : 'Edit Task'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                initialValue: _title,
                decoration: const InputDecoration(
                  labelText: 'Task Title',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
                onSaved: (value) => _title = value!,
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _description,
                decoration: const InputDecoration(
                  labelText: 'Description (Optional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                onSaved: (value) => _description = value ?? '',
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _poolArea,
                items: _poolAreas.map((area) {
                  return DropdownMenuItem(
                    value: area,
                    child: Text(area),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _poolArea = value;
                    });
                  }
                },
                decoration: const InputDecoration(
                  labelText: 'Pool Area',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _assignedTo,
                items: _staffMembers.map((staff) {
                  return DropdownMenuItem(
                    value: staff,
                    child: Text(staff),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _assignedTo = value;
                    });
                  }
                },
                decoration: const InputDecoration(
                  labelText: 'Assigned To',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Due Date & Time', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _dueDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (date != null) {
                          setState(() {
                            _dueDate = DateTime(
                              date.year,
                              date.month,
                              date.day,
                              _dueDate.hour,
                              _dueDate.minute,
                            );
                          });
                        }
                      },
                      child: Text(DateFormat('MMM d, yyyy').format(_dueDate)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.fromDateTime(_dueDate),
                        );
                        if (time != null) {
                          setState(() {
                            _dueDate = DateTime(
                              _dueDate.year,
                              _dueDate.month,
                              _dueDate.day,
                              time.hour,
                              time.minute,
                            );
                          });
                        }
                      },
                      child: Text(DateFormat('h:mm a').format(_dueDate)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Priority', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildPriorityOption(1, 'High', Icons.priority_high, Colors.red),
                  _buildPriorityOption(2, 'Medium', Icons.low_priority, Colors.orange),
                  _buildPriorityOption(3, 'Low', Icons.arrow_downward, Colors.green),
                ],
              ),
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
          onPressed: _saveForm,
          child: const Text('SAVE'),
        ),
      ],
    );
  }

  Widget _buildPriorityOption(int priority, String label, IconData icon, Color color) {
    final isSelected = _priority == priority;
    return GestureDetector(
      onTap: () {
        setState(() {
          _priority = priority;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.2) : Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? color : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isSelected ? color : Colors.grey[600]),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? color : Colors.grey[800],
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _saveForm() {
    if (_formKey.currentState?.validate() ?? false) {
      _formKey.currentState?.save();
      
      final task = SwimmingTask(
        id: widget.task?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        title: _title,
        description: _description,
        poolArea: _poolArea,
        dueDate: _dueDate,
        assignedTo: _assignedTo,
        priority: _priority,
        status: widget.task?.status ?? 'pending',
        completedAt: widget.task?.completedAt,
      );
      
      widget.onSave(task);
    }
  }
}

class _TaskDetailsSheet extends StatelessWidget {
  final SwimmingTask task;
  final Function(SwimmingTask) onUpdate;
  final VoidCallback onDelete;

  const _TaskDetailsSheet({
    Key? key,
    required this.task,
    required this.onUpdate,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isCompleted = task.status == 'completed';
    
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Checkbox(
                value: isCompleted,
                onChanged: (value) {
                  onUpdate(task.copyWith(
                    status: value == true ? 'completed' : 'pending',
                    completedAt: value == true ? DateTime.now() : null,
                  ));
                },
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  task.title,
                  style: Theme.of(context).textTheme.headline6?.copyWith(
                        decoration: isCompleted ? TextDecoration.lineThrough : null,
                      ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () {
                  Navigator.pop(context);
                  showDialog(
                    context: context,
                    builder: (context) => _TaskForm(
                      task: task,
                      onSave: onUpdate,
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Delete Task'),
                      content: const Text('Are you sure you want to delete this task?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('CANCEL'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                            onDelete();
                          },
                          style: TextButton.styleFrom(foregroundColor: Colors.red),
                          child: const Text('DELETE'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
          if (task.description.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'Description',
              style: Theme.of(context).textTheme.subtitle1?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(task.description),
          ],
          const SizedBox(height: 16),
          _buildDetailRow(Icons.place, 'Pool Area', task.poolArea),
          const SizedBox(height: 8),
          _buildDetailRow(Icons.person, 'Assigned To', task.assignedTo),
          const SizedBox(height: 8),
          _buildDetailRow(
            Icons.access_time,
            'Due Date',
            DateFormat('MMM d, yyyy h:mm a').format(task.dueDate),
            isOverdue: !isCompleted && task.dueDate.isBefore(DateTime.now()),
          ),
          if (isCompleted && task.completedAt != null) ...[
            const SizedBox(height: 8),
            _buildDetailRow(
              Icons.check_circle,
              'Completed On',
              DateFormat('MMM d, yyyy h:mm a').format(task.completedAt!),
            ),
          ],
          const SizedBox(height: 8),
          _buildDetailRow(
            Icons.flag,
            'Priority',
            _getPriorityLabel(task.priority),
            priority: task.priority,
          ),
          const SizedBox(height: 24),
          if (!isCompleted)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  onUpdate(task.copyWith(
                    status: 'completed',
                    completedAt: DateTime.now(),
                  ));
                },
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('MARK AS COMPLETED'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value, {
    bool isOverdue = false,
    int? priority,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: isOverdue ? Colors.red : Colors.grey[600]),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 2),
              if (priority != null) ...[
                _buildPriorityIndicator(priority),
              ] else ...[
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    color: isOverdue ? Colors.red : Colors.black87,
                    fontWeight: isOverdue ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPriorityIndicator(int priority) {
    Color color;
    String label;
    
    switch (priority) {
      case 1:
        color = Colors.red;
        label = 'High Priority';
        break;
      case 2:
        color = Colors.orange;
        label = 'Medium Priority';
        break;
      case 3:
        color = Colors.green;
        label = 'Low Priority';
        break;
      default:
        color = Colors.grey;
        label = 'Unknown Priority';
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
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

  String _getPriorityLabel(int priority) {
    switch (priority) {
      case 1:
        return 'High';
      case 2:
        return 'Medium';
      case 3:
        return 'Low';
      default:
        return 'Unknown';
    }
  }
}
