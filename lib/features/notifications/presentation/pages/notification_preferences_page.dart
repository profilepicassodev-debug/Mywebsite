import 'package:flutter/material.dart';
import '../../data/repositories/notification_repository_impl.dart';
import '../../../../core/network/api_client.dart';

class NotificationPreferencesPage extends StatefulWidget {
  const NotificationPreferencesPage({Key? key}) : super(key: key);

  @override
  State<NotificationPreferencesPage> createState() =>
      _NotificationPreferencesPageState();
}

class _NotificationPreferencesPageState
    extends State<NotificationPreferencesPage> {
  late final NotificationRepositoryImpl _repository;
  
  final List<NotificationType> _notificationTypes = [
    NotificationType(
      code: 'PT_FOLLOWUP_ENQUIRY',
      name: 'PT Followup for Enquiry',
      description: 'Notifications for PT followup tasks',
    ),
    NotificationType(
      code: 'FORMALITY_SERVICE_CALL',
      name: 'Service Calls',
      description: 'Formality and service call reminders',
    ),
    NotificationType(
      code: 'FIFTEEN_DAY_WORKOUT_CALL',
      name: '15 Day Workout Call',
      description: 'Workout followup calls after 15 days',
    ),
    NotificationType(
      code: 'BUDDY_REFERRAL',
      name: 'Buddy Referral',
      description: 'Notifications for buddy referrals',
    ),
    NotificationType(
      code: 'BC_BOOKING',
      name: 'BC Booking',
      description: 'Body composition booking notifications',
    ),
    NotificationType(
      code: 'BC_RENEWAL',
      name: 'BC Renewal',
      description: 'BC renewal reminders',
    ),
    NotificationType(
      code: 'PT_RENEWAL',
      name: 'PT Renewal',
      description: 'Personal training renewal reminders',
    ),
    NotificationType(
      code: 'MEMBERSHIP_RENEWAL',
      name: 'Membership Renewal',
      description: 'Membership renewal reminders',
    ),
    NotificationType(
      code: 'CALL_FOLLOWUP',
      name: 'Call Followup',
      description: 'Call followup reminders',
    ),
    NotificationType(
      code: 'SLOTS_PENDING',
      name: 'Pending Slots',
      description: 'Notifications for pending slots',
    ),
    NotificationType(
      code: 'BC_TODAY',
      name: 'Today\'s BC Appointments',
      description: 'Daily BC appointment reminders',
    ),
    NotificationType(
      code: 'BDAY_CALL_ASSIGNED',
      name: 'Birthday Calls',
      description: 'Assigned birthday call reminders',
    ),
    NotificationType(
      code: 'DIET_PLAN_UPDATE',
      name: 'Diet Plan Updates',
      description: 'Notifications for diet plan changes',
    ),
    NotificationType(
      code: 'MEMBER_QUERY',
      name: 'Member Queries',
      description: 'Notifications for member queries',
    ),
    NotificationType(
      code: 'ABSENT_MEMBER',
      name: 'Absent Members',
      description: 'Notifications for absent members',
    ),
  ];

  Map<String, bool> _preferences = {};
  Map<String, List<String>> _channels = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _repository = NotificationRepositoryImpl(apiClient: ApiClient());
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Load preferences for each notification type
      for (final type in _notificationTypes) {
        final prefs = await _repository.getPreferences(
          notificationTypeCode: type.code,
        );
        _preferences[type.code] = prefs['enabled'] ?? true;
        _channels[type.code] = List<String>.from(prefs['channels'] ?? ['app']);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading preferences: $e')),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _updatePreference(
    String typeCode,
    bool enabled,
    List<String> channels,
  ) async {
    try {
      await _repository.updatePreferences(
        notificationTypeCode: typeCode,
        enabled: enabled,
        channels: channels,
      );
      
      setState(() {
        _preferences[typeCode] = enabled;
        _channels[typeCode] = channels;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating preference: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Preferences'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _notificationTypes.length,
              itemBuilder: (context, index) {
                final type = _notificationTypes[index];
                final isEnabled = _preferences[type.code] ?? true;
                final channels = _channels[type.code] ?? ['app'];

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: ExpansionTile(
                    leading: Icon(
                      isEnabled ? Icons.notifications_active : Icons.notifications_off,
                      color: isEnabled ? Theme.of(context).primaryColor : Colors.grey,
                    ),
                    title: Text(
                      type.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(type.description),
                    trailing: Switch(
                      value: isEnabled,
                      onChanged: (value) {
                        _updatePreference(type.code, value, channels);
                      },
                    ),
                    children: [
                      if (isEnabled) ...[
                        const Divider(),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Delivery Channels:',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                children: [
                                  _buildChannelChip(
                                    'App',
                                    'app',
                                    Icons.phone_android,
                                    type.code,
                                    channels,
                                  ),
                                  _buildChannelChip(
                                    'Email',
                                    'email',
                                    Icons.email,
                                    type.code,
                                    channels,
                                  ),
                                  _buildChannelChip(
                                    'WhatsApp',
                                    'whatsapp',
                                    Icons.message,
                                    type.code,
                                    channels,
                                  ),
                                  _buildChannelChip(
                                    'SMS',
                                    'sms',
                                    Icons.sms,
                                    type.code,
                                    channels,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildChannelChip(
    String label,
    String channel,
    IconData icon,
    String typeCode,
    List<String> currentChannels,
  ) {
    final isSelected = currentChannels.contains(channel);

    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 4),
          Text(label),
        ],
      ),
      selected: isSelected,
      onSelected: (selected) {
        final newChannels = List<String>.from(currentChannels);
        if (selected) {
          newChannels.add(channel);
        } else {
          newChannels.remove(channel);
        }
        
        if (newChannels.isNotEmpty) {
          _updatePreference(typeCode, true, newChannels);
        }
      },
    );
  }
}

class NotificationType {
  final String code;
  final String name;
  final String description;

  NotificationType({
    required this.code,
    required this.name,
    required this.description,
  });
}
